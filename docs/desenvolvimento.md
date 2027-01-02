# Desenvolvimento

## Stack

| Pacote | Uso |
|---|---|
| Flutter ≥ 3.32 / Dart ≥ 3.5 | framework |
| `drift` + `drift_dev` | banco de dados SQLite local |
| `flutter_riverpod` + `riverpod_generator` | estado e DI |
| `workmanager` | tarefa periódica (lembretes, widget, sync e clima) no Android |
| `flutter_local_notifications` | notificações locais |
| `home_widget` | widget de tela inicial (Android) |
| `pdf` + `printing` + `qr` | etiquetas com QR code (PDF, impressão) |
| `mobile_scanner` | leitura das etiquetas pela câmera (Android/iOS/macOS) |
| `app_links` | links `polypodium://` que abrem o app (widget, etiquetas) |
| `http` | chamadas HTTP para o servidor de sync |
| `shared_preferences` | preferências e lista de jardins, com a sessão de cada um |
| `image_picker` | fotos das plantas |
| `polypodium_core` | regras de sync e de rega pelo clima, comuns ao servidor |
| `geolocator` | coordenadas para localizações |
| `uuid` | geração de UUIDs no cliente |

Arquitetura feature-first com camadas (`domain`, `data`, `presentation`) e UI em estilo glassmorphism.

## Rodar localmente

```bash
# 1. Instalar dependências
flutter pub get

# 2. Gerar código (Drift + Riverpod) — obrigatório após clonar
dart run build_runner build --delete-conflicting-outputs

# 3. Rodar no dispositivo/emulador conectado
flutter run
```

O gerador de código precisa ser reexecutado sempre que arquivos anotados com `@riverpod`, `@DriftDatabase` ou `@DriftAccessor` forem modificados.

```bash
flutter analyze   # lint
flutter test      # testes
```

## Widget de tela inicial (Android)

O widget mostra as tarefas atrasadas e de hoje da agenda (até 5 linhas) do workspace ativo. O conteúdo é um snapshot JSON já localizado, montado em Dart (`buildHomeWidgetSnapshot`) e gravado com `home_widget` na chave `agenda_snapshot`; o `AgendaWidgetProvider` (Kotlin) só o desenha. O snapshot é republicado:

- com o app aberto, a cada mudança do `agendaTasksProvider` (com debounce de 1 s) — inclusive troca de workspace e o refresh ao voltar para o app;
- na tarefa de 12 h do WorkManager, depois de reagendar os lembretes;
- depois das ações "Reguei"/"Lembrar em 3 h" das notificações e do botão "Reguei" do próprio widget (que roda em segundo plano, sem abrir o app).

O snapshot guarda o dia em que foi calculado. A atualização periódica do widget (`updatePeriodMillis`, 1 h) compara esse dia com a data do aparelho e, se virou o dia, pede uma vez um snapshot novo ao Dart em segundo plano — então os rótulos "hoje"/"atrasado" ficam no máximo ~1 h desatualizados depois da meia-noite (mais, se o sistema adiar a atualização; abrir o app sempre atualiza). Tocar no widget abre a agenda; tocar numa linha abre a planta.

## Etiquetas com QR code

"Gerar etiquetas" (no detalhe da planta e no modo de seleção da Home) monta um PDF A4 com uma etiqueta por planta — QR code, apelido, nome popular e científico e, opcionalmente, localização e data de aquisição — em dois formatos de folha: 3 × 8 (70 × 37 mm) ou 2 × 5 (99 × 57 mm). O PDF é gerado em Dart puro (`buildLabelsPdf`, pacote `pdf`) com as fontes embutidas do PDF (Helvetica, Latin-1): acentos saem normalmente, emojis e outros alfabetos são omitidos. "Imprimir" abre o diálogo de impressão do sistema (`printing`); o PDF também pode ser compartilhado (Android/iOS) ou salvo (desktop).

O QR code guarda `polypodium://plant/<id da planta>`. Vasos também têm etiqueta (no detalhe do vaso), com `polypodium://pot/<id do vaso>` e o código curto. Todos os links `polypodium://` (do widget e das etiquetas) passam pelo mesmo parser, `AppLink.parse`.

"Escanear etiqueta", no topo da Home, abre a câmera (`mobile_scanner`, só Android, iOS e macOS — no Windows e no Linux a ação não aparece) e abre a planta lida. A planta é procurada no workspace ativo; se não existir ali (ou foi excluída), o app avisa "Planta não encontrada neste espaço".

A câmera do sistema também abre o app na planta: o Android registra o esquema `polypodium://plant` num intent-filter `VIEW`/`BROWSABLE` da `MainActivity` e o iOS declara o esquema em `CFBundleURLTypes`. Os links que abrem ou chegam ao app — inclusive os toques no widget, que antes vinham pelo `home_widget` — chegam ao Dart pelo `app_links` (`uriLinkStream`, que também entrega o link que lançou o app) e são tratados pelo `AppLinkHandler`. O deep linking próprio do Flutter fica desligado (`flutter_deeplinking_enabled` / `FlutterDeepLinkingEnabled`) para o link não ser empurrado também como rota.

## Sincronização

Em **Mais → Gerenciar jardins → Conectar a um servidor** informe a URL de um [Polypodium Server](https://github.com/bruno1pb13/Polypodium_server) e faça login. O botão de sync fica no topo do **Início**. Na interface um workspace se chama "jardim"; no código e neste guia ele continua sendo `Workspace`.

Navegação: no celular, a barra inferior tem **Início**, **Plantas**, **Agenda** e **Mais**; em telas largas, as mesmas telas ficam na barra lateral.

Com o app aberto, o `AutoSyncController` sincroniza periodicamente (a cada 5 min; 30 min quando o Android reporta economia de bateria), além do sync ao abrir o app, no pull-to-refresh e pelo botão manual. No Android, a tarefa periódica do WorkManager (a cada 12 h, a mesma que reagenda os lembretes) também faz uma passada de sync (pull + push, incluindo fotos) antes de reagendar, se o workspace ativo for remoto com login e a sincronização automática estiver ligada; é pulada se houve sync nos últimos 35 min. A passada tem timeout de 60 s e qualquer falha (offline, sessão expirada) só é registrada no log — o reagendamento dos lembretes sempre roda. Os cursores de sync só avançam (`SyncCursorsDao.setCursor`), então uma passada em segundo plano concorrente com a do app não os regride; pull e push são idempotentes (last-write-wins). No iOS não há sync em segundo plano.

### Cursores

Ficam na tabela `sync_cursors`, no banco de cada jardim, com a chave (`peerId`, `direction`); hoje o único `peerId` é `server`.

| `direction` | O que marca | Quando some |
|---|---|---|
| `pull` | maior `rev` do servidor já aplicado aqui | nunca |
| `push` | maior `localRev` já entregue ao servidor | nunca |
| `backfill:<tipos>` | até onde foi a busca, desde o `rev` 0, de tipos de registro que esta versão passou a conhecer | ao terminar |
| `backfill-entities:<entidades>` | o mesmo, para entidades novas (vasos, fotos extras) | ao terminar |
| `repush:<tipo>` | até onde foi o reenvio das linhas de um tipo que o servidor passou a guardar | ao terminar |

### Conflitos e compatibilidade

A resolução de conflitos é last-write-wins, com a mesma regra no app e no servidor: o `updatedAt` mais novo vence e, em empate exato, vence o maior `deviceId`; reenviar a mesma mudança não altera nada. Para isso cada linha sincronizada guarda o `deviceId` de quem escreveu a versão atual: as escritas locais (inclusive as dos isolates de notificação e do WorkManager) gravam o `deviceId` do workspace ativo, informado ao `AppDatabase` ao abri-lo, e uma linha recebida no pull guarda o do remetente. No workspace local, e nas linhas anteriores ao schema v15, o `deviceId` é nulo e conta como string vazia, perdendo qualquer empate contra um dispositivo conhecido. O backup exporta o `deviceId` e o usa no desempate ao importar; a linha importada é uma escrita local e recebe o `deviceId` deste aparelho. O comparador (`incomingWins`) e o modelo de mudança do sync (`SyncChange`) vêm do pacote compartilhado [`polypodium_core`](https://github.com/bruno1pb13/polypodium_core), usado também pelo servidor, que roda os mesmos vetores de teste contra o seu `ON CONFLICT`. Mudar a regra é mudar o pacote, gerar uma nova tag e atualizar o `ref` aqui e no servidor.

Novos valores de `EntryType` não exigem nada no sync: o pull declara no header `X-Polypodium-Entry-Types` todos os `EntryType.values` desta build, e o servidor só envia registros desses tipos. Versões até a v2.7.2 não mandam o header e travariam ao receber um tipo desconhecido, então o servidor só lhes envia os 10 tipos originais. Para não perder os registros que ficaram ocultos atrás do cursor, o app guarda na tabela `sync_entry_types` (no banco do workspace, ao lado do cursor) os tipos que já declarou ao servidor — sem registro, assume os 10 originais se já tinha cursor de pull e todos os atuais se é um aparelho novo. Quando a build passa a conhecer tipos fora desse conjunto, cada sync (inclusive o de segundo plano), depois do pull e do push normais, faz um pull à parte desde `rev` 0 só de `entry` e só dos tipos novos (`entities=entry` no servidor), com cursor próprio na `sync_cursors` (`backfill:<tipos>`), aplicando pelo mesmo caminho do pull (LWW, fotos). Ao terminar, os tipos passam a declarados e o cursor do backfill é apagado; se for interrompido, continua dele no próximo sync. Um servidor que não ecoa `entities` na resposta é anterior à restrição: o backfill é dispensado e os tipos marcados como declarados, sem baixar tudo de novo. O import de backup dessas versões antigas continua rejeitando tipos novos.

Um registro pode ter várias fotos. A primeira continua em `entries.photoPath`, como sempre, e as demais ficam na tabela `entry_photos` (schema v20), sincronizada como a entidade `entry_photo` (`entryId`, `position`, e a foto como `photoKey`, igual ao registro). Cada arquivo sobe e desce pelo mesmo canal de fotos (`PUT/GET /photos/<id><ext>`), e as linhas da `entry_photos` são gravadas depois do registro, então chegam a outro aparelho depois dele. Versões até a v2.8 ignoram entidades desconhecidas tanto no pull (`applyRemoteChange` não tem `default`) quanto no download de fotos (só olham `entityType == 'entry'`): mostram só a primeira foto. Como o cursor delas passa por cima das linhas ignoradas, o app guarda em `sync_entity_types` as entidades que já aplica e, ao passar a aplicar uma nova, faz uma vez um pull à parte dela desde `rev` 0 (`entities=entry_photo`, cursor `backfill-entities:<entidades>`), como no backfill de tipos de registro. Um servidor que ecoa `entities` sem a entidade ainda não a guarda: o backfill fica pendente e é tentado de novo nos próximos syncs. Um servidor antigo descarta as fotos extras recebidas no push; veja abaixo como elas são reenviadas depois que ele é atualizado.

O mesmo vale no push para qualquer entidade que o servidor ainda não guarda (`entry_photo`, `reminder` e `defensivo` chegaram ao servidor depois das demais): ele a descarta, e o cursor de push passa por cima dela. Para não perder essas linhas quando servidor e app são atualizados fora de ordem, o servidor informa em cada pull os tipos que guarda (`supportedEntities`) e, em cada push, os que descartou do lote (`ignoredEntityTypes`); servidores anteriores não mandam nenhum dos dois e o app segue como antes. O app guarda em `sync_confirmed_entity_types` (schema v21, por servidor, ao lado do cursor de push) os tipos que o servidor confirmou guardar. Depois do pull, cada tipo que o servidor informa guardar e ainda não está confirmado é tratado assim:

- `species`, `plant`, `entry`, `location` e `soil` (com `bed`, os tipos do primeiro servidor com tabelas `mat_*`) nunca foram descartados: são confirmados direto, sem reenvio;
- num aparelho que nunca fez push (cursor de push 0), todos são confirmados direto — o push normal já envia tudo;
- os demais são reenviados uma vez: depois do push normal, todas as linhas locais do tipo (vivas e tombstones, só as escritas aqui — as recebidas no pull vieram do servidor) vão de novo com o `updatedAt`/`deviceId` atuais, o que o LWW do servidor torna idempotente. As fotos passam pelo mesmo `_prepareOutgoingPhoto`, mas antes de subir cada arquivo o app pergunta ao servidor se ele já o tem (`HEAD /photos/<chave>`): o arquivo subiu no push original mesmo com a linha descartada, então em geral nada é reenviado. O reenvio tem cursor próprio na `sync_cursors` (`repush:<tipo>`), é retomado de onde parou se interrompido (inclusive no sync em segundo plano, que roda o mesmo fluxo dentro dos 60 s) e, ao terminar, confirma o tipo e apaga o cursor.

Um tipo que o servidor deixa de informar, ou que aparece em `ignoredEntityTypes` (servidor revertido para uma versão anterior), perde a confirmação e é reenviado quando voltar. Na prática, o primeiro sync de um aparelho existente com um servidor atualizado reenvia uma vez as linhas locais de `entry_photo`, `reminder` e `defensivo`.

### Fotos

O banco guarda só o caminho; os arquivos ficam na pasta do app e, no servidor, sob a chave `<id><ext>`. Cada arquivo sobe antes do registro que o usa e desce depois dele.

- Uma foto que não dá para transferir (arquivo sumiu, 404, 413, outros 4xx) não para o sync: fica em `photo_records`, tabela só deste aparelho, e é tentada de novo uma vez por dia.
- Falha de rede, 5xx e 401 interrompem a passada, que continua no próximo sync.
- O registro enviado sem a foto leva `photoUnavailable: true`, e quem recebe mantém a foto que já tem.
- Nada apaga fotos sem o usuário pedir: não existe limpeza de arquivos órfãos.

### Vasos

Vários vasos podem guardar várias plantas (`pots`, schema v22; `plants.potId`, nulo = sem vaso). No app a entidade se chama vaso (`PotsTable`, `lib/features/pots/`), mas no sync ela trafega como **`bed`**: o servidor guarda linhas `bed` (`mat_beds`) desde as primeiras tabelas por entidade, então não precisou de mudança no servidor nem de reenvio (`bed` está em `originalServerEntityTypes`). Como versões anteriores ignoravam `bed` no pull, um aparelho existente faz uma vez o backfill da entidade desde `rev` 0, como no `entry_photo`. O payload da planta ganhou `potId`; clientes antigos não o mandam e a planta fica sem vaso (mesma troca aceita para `coverPhotoId`). O backup exporta a seção `pots` e o `potId` das plantas.

Mover uma planta de vaso (`PotsRepository.movePlantsToPot`) é uma escrita local comum e, por padrão, registra um replantio (`RepottingDetails` com `fromPotId`, `toPotId` e o nome do vaso copiado em `toPotName`). Pôr a planta num vaso com localização leva a planta para lá; mudar a localização do vaso (edição ou "Mover vaso para…") move junto as plantas vivas dele, cada uma com o seu `updatedAt`, então chegam aos outros aparelhos como escritas normais — ao aplicar um vaso recebido no pull nada é propagado de novo. Excluir um vaso tira as plantas dele. "Novo registro no vaso" cria um registro por planta ativa no vaso no momento de salvar, só dos tipos de `potCompatibleEntryTypes`.

### Jardins compartilhados

No servidor os dados pertencem a **jardins**: cada conta tem um jardim pessoal e pode criar outros e compartilhá-los com outras contas do mesmo servidor (dono adiciona e remove membros pelo e-mail; membro pode sair). No app, cada jardim é um workspace remoto à parte, com o próprio banco: o `Workspace` guarda `gardenId`/`gardenName` (nulos = jardim pessoal), e o `SyncHttpClient`/`PhotoSyncClient` desse workspace mandam `X-Polypodium-Garden: <gardenId>` em todas as requisições de sync e de fotos. Sem `gardenId` o header não vai, e o servidor usa o jardim pessoal — o mesmo que versões anteriores do app (e workspaces criados antes desta) sempre sincronizaram; servidores anteriores aos jardins ignoram o header. Como cada jardim tem o seu banco, os cursores (`sync_cursors`, por peer) já ficam separados; no servidor o cursor é por aparelho e jardim.

Ao adicionar um workspace remoto, depois do login o app lista os jardins da conta (`GET /gardens`); se houver mais de um, pergunta qual sincronizar (o pessoal fica sem `gardenId`). Na tela de cada jardim com servidor e login: **Membros do jardim** (`GardenMembersScreen`: lista; o dono adiciona por e-mail e remove, o membro pode sair), **Abrir outro jardim** e **Novo jardim compartilhado** — estes dois criam (ou reaproveitam, se já existir) um workspace para o jardim, com a mesma sessão (token e `deviceId`) do workspace de origem, e o ativam; o novo jardim começa vazio (não há migração dos dados locais para ele). Um sync recusado com `403` num workspace com `gardenId` vira `GardenAccessDeniedException` ("você não é mais membro deste jardim"). Os conflitos seguem o mesmo LWW: aparelhos de contas diferentes escrevendo no mesmo jardim são tratados como aparelhos quaisquer.

A capa da planta (`plants.coverPhotoId`, schema v19) guarda o id da foto escolhida — o id do registro para a primeira foto ou o da linha da `entry_photos` — e não o caminho, que é diferente em cada aparelho. Sem escolha, ou se a foto foi apagada, a capa é a foto mais recente.

## Clima

Dois caminhos, nunca misturados:

- **jardim só do aparelho**: o app busca a previsão no Open-Meteo, se o usuário ligar a opção em **Configurações → Previsão do tempo**, e calcula o ajuste da rega;
- **jardim com servidor**: previsão e ajuste vêm do servidor. O aparelho não consulta o Open-Meteo nem calcula nada, mesmo com a previsão desligada no servidor.

O cálculo é o mesmo, do `polypodium_core`. O aviso de frio e calor do painel (`temperatureAlertsProvider`) só compara a previsão que já existe com os limites do usuário.

## Acesso por IA e Home Assistant

Os dois usam o servidor MCP do backend com um token por jardim, criado na tela do jardim em **Acesso por IA (MCP)**. O administrador precisa ligar o MCP no servidor. O app só gerencia os tokens; a integração do Home Assistant fica em repositório próprio.

## Plantas comuns

`assets/data/starter_species.json` tem os cuidados sugeridos. A toxicidade só é preenchida com fonte, registrada em [toxicidade-plantas.md](toxicidade-plantas.md); um teste confere se os dois arquivos batem.

## Versão

O `version` do `pubspec.yaml` é só um marcador: o workflow de release o troca pela versão da tag. Não o altere ao lançar. O passo a passo está em [build.md](build.md#lançar-uma-versão).
