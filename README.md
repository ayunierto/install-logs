# Arch install scripts

## Arch env
Configura variables en `arch.env`. Todos los scripts (`arch-install`, `arch-users.sh`, `arch-desktop.sh`) lo cargan si existe. Variables clave:
- Particiones: EFI_PART, ROOT_PART, HOME_PART, MOUNTPOINT
- Sistema base: HOSTNAME, USERNAME, TIMEZONE, LOCALE_GENERATE, LOCALE_LANG, BOOTLOADER_ID, EXTRA_PKGS (lista separada por espacios)
- Post-install: GREETER_CMD, GREETER_USER, ENABLE_SEATD_GREETD, ENABLE_AMD_STACK, INSTALL_LIB32

## Flujo rápido
1. Edita `arch.env` con tus valores.
2. En live ISO (root):
   - `chmod +x arch-install`
   - `./arch-install` (formatea y monta según variables; instala base, grub, NetworkManager)
3. Reinicia al nuevo sistema, entra como root.
4. En el sistema instalado (root):
   - `chmod +x arch-users.sh` y `./arch-users.sh` (contraseñas, usuario, sudoers)
   - `chmod +x arch-desktop.sh` y `./arch-desktop.sh` (seatd/greetd/tuigreet, stack AMD opcional)

## Notas
- `arch-install` exige root y confirma antes de formatear ROOT/HOME.
- `arch-users.sh` exige root; crea usuario (si no existe), pide contraseñas y habilita sudo para %wheel.
- `arch-desktop.sh` exige root; opcionalmente instala seatd/greetd/tuigreet y stack AMD (lib32 solo si multilib está habilitado) y mantiene backup de `/etc/greetd/config.toml` antes de sobreescribir.
- Ajusta `GREETER_CMD` si usas otro WM/DE.
