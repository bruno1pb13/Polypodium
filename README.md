# Polypodium

[![CI](https://github.com/bruno1pb13/Polypodium/actions/workflows/flutter_ci.yml/badge.svg)](https://github.com/bruno1pb13/Polypodium/actions/workflows/flutter_ci.yml)
[![Release](https://img.shields.io/github/v/release/bruno1pb13/Polypodium)](https://github.com/bruno1pb13/Polypodium/releases/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

App **offline-first** para gerenciar sua coleção de plantas. Todos os dados ficam no seu aparelho — sem conta, sem anúncios, sem coleta de dados. Sincronização e previsão do tempo são opcionais e vêm desligadas.

- 🌱 **Diário por planta** — regas, podas, adubações, pragas, floração, fotos e observações em linha do tempo, sem limite de registros.
- 🗓️ **Agenda** — o que fazer hoje e nos próximos dias, com adiar, pular e marcar vários de uma vez.
- 💧 **Lembretes** — notificações locais com frequência por planta. No Linux e no Windows, enquanto o app está aberto.
- 🪴 **Vasos** — várias plantas no mesmo vaso, jardineira ou canteiro, com o histórico de replantios.
- 🌦️ **Rega ajustada ao clima** (opcional) — a chuva adia a rega dos locais ao ar livre, o calor adianta, e o painel avisa de frio e calor fortes.
- 🏷️ **Etiquetas com QR code** — gere em PDF, imprima e abra a planta pela câmera do celular.
- 📖 **Espécies** — nomes científicos da Flora do Brasil embutidos no app e cerca de 150 plantas comuns com sugestões de cuidado.
- 📍 **Solos e localizações** — catálogo de solos com fotos e localizações com coordenadas.
- 🔄 **Sincronização opcional** — entre aparelhos, com um [servidor hospedado por você](https://github.com/bruno1pb13/Polypodium_server).
- 👥 **Jardins compartilhados** — cuide do mesmo jardim com outras pessoas do servidor.
- 🤖 **Integrações** — pelo servidor, assistentes de IA ([MCP](https://modelcontextprotocol.io)) e Home Assistant leem e registram cuidados, se você permitir.

As novidades de cada versão estão no [CHANGELOG](CHANGELOG.md).

## Download

| Plataforma | Onde |
|---|---|
| Android | [Google Play](https://play.google.com/store/apps/details?id=com.zapperbrz.polypodium) |
| Windows | [Microsoft Store](https://apps.microsoft.com/detail/9ngjqhv1jn76) |
| Linux | [AppImage](https://github.com/bruno1pb13/Polypodium/releases/latest) |

## Desenvolvimento

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # gera código Drift/Riverpod
flutter run
```

- [Guia de desenvolvimento](docs/desenvolvimento.md) — stack, geração de código, testes.
- [Builds de distribuição](docs/build.md) — AppImage (Linux), MSIX/ZIP (Windows), limitações por plataforma e como lançar uma versão.
- [Toxicidade das plantas comuns](docs/toxicidade-plantas.md) — a fonte de cada planta da lista.

## Servidor de sincronização

O app é completo sem servidor. Para sincronizar entre aparelhos, hospede o [Polypodium Server](https://github.com/bruno1pb13/Polypodium_server) com Docker e, no app, abra **Mais → Gerenciar jardins → Conectar a um servidor**.

## Licença

[MIT](LICENSE)
