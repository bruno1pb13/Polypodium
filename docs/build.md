# Builds de distribuição

## Linux (AppImage)

### Pré-requisitos

Dependências de sistema:

```bash
sudo pacman -S gtk3 ninja cmake pkg-config libnotify
# ou no Ubuntu/Debian:
# sudo apt install libgtk-3-dev libnotify-dev ninja-build cmake pkg-config
```

`appimagetool` no PATH:

```bash
mkdir -p ~/.local/bin
wget -O ~/.local/bin/appimagetool-x86_64.AppImage \
  https://github.com/AppImage/AppImageKit/releases/download/continuous/appimagetool-x86_64.AppImage
chmod +x ~/.local/bin/appimagetool-x86_64.AppImage
```

Na primeira build (Linux e Windows), o CMake do plugin `printing` (impressão das etiquetas) baixa o pdfium de [pdfium-binaries](https://github.com/bblanchon/pdfium-binaries), então é preciso internet; no Linux a `libpdfium.so` vai junto no `lib/` do bundle.

### Gerar o AppImage

```bash
./linux/packaging/build_appimage.sh
# saída: build/Polypodium-x86_64.AppImage
```

O AppImage é auto-contido — basta torná-lo executável e rodar:

```bash
chmod +x build/Polypodium-x86_64.AppImage
./build/Polypodium-x86_64.AppImage
```

### Limitações no Linux

| Funcionalidade | Comportamento |
|---|---|
| Lembretes de rega | Só com o app aberto — não há tarefa em segundo plano no desktop |
| Geolocalização | Indisponível — `geolocator` não suporta Linux |
| Escanear etiqueta | Indisponível — `mobile_scanner` não suporta Linux (gerar e imprimir etiquetas funciona) |
| Sync com servidor | Funciona normalmente via HTTP |

## Windows (MSIX e ZIP)

O script de build gera o instalador (`.msix`) e a versão portátil (`.zip`):

```powershell
.\windows\packaging\build_windows.ps1
```

Artefatos de saída:

- **Instalador:** `build\windows\x64\runner\Release\Polypodium.msix`
- **Portátil:** `build\Polypodium-Windows-Portable.zip`

### Limitações no Windows

| Funcionalidade | Comportamento |
|---|---|
| Lembretes de rega | Só com o app aberto — `workmanager` não suporta Windows |
| Geolocalização | Funciona normalmente via Windows Location Services |
| Escanear etiqueta | Indisponível — `mobile_scanner` não suporta Windows (gerar e imprimir etiquetas funciona) |
| Sync com servidor | Funciona normalmente via HTTP |

## Lançar uma versão

1. Em `CHANGELOG.md`, troque `Unreleased` pelo número e pela data e abra uma seção `Unreleased` vazia.
2. Confira se `pubspec.lock` aponta para uma tag publicada do `polypodium_core`, e não para um `pubspec_overrides.yaml` local.
3. Com tudo no `master` e o CI verde, crie e envie a tag `vX.Y.Z` (ou `vX.Y.Z+BUILD`). A versão do `pubspec.yaml` é um marcador: o workflow usa a da tag.
4. O `release.yml` roda a análise e os testes, compila e publica a release no GitHub com o APK, o AppImage e o ZIP do Windows.
5. Baixe dos artefatos da execução o `aab` e o `windows-msix` e envie ao Play Console e ao Partner Center. Eles não vão para a release.
6. Se a versão depende de algo novo no servidor, lance o servidor antes.

Os nomes dos arquivos da release são os que o app procura para avisar de atualizações (`lib/core/updates/github_update_checker.dart`); não os mude.
