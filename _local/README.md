# _local - machine-specific files (not gitignored, same convention as Deployables)

IDE settings backups. GameMaker stores these per USER, not per project, so they
already apply to every project opened in this IDE. These copies exist so the
setup can be restored on another machine:

- `local_settings.json`  -> %APPDATA%\GameMakerStudio2\<user>\local_settings.json
- `remapped_hotkeys.json` -> %APPDATA%\GameMakerStudio2\<user>\remapped_hotkeys.json
- `GameMakerDarkDefault.tmTheme` -> %APPDATA%\GameMakerStudio2\<user>\Themes\

Restore with the IDE closed (it rewrites these files on exit).
