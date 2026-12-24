# dotfiles

Configurações e scripts do meu notebook com **Arch Linux + KDE Plasma** (Intel UHD + NVIDIA RTX 3050, gráficos híbridos).

O Arch foi instalado **na mão**, sem instalador automático. O passo a passo está em **[sistema/INSTALACAO.md](sistema/INSTALACAO.md)**.

## O que tem aqui

| Pasta | Conteúdo |
|---|---|
| `bash/` | `.bashrc` e `.bash_profile`: prompt com [Starship](https://starship.rs), `fastfetch` ao abrir o terminal e um atalho para rodar um jogo de Windows pelo Wine na GPU NVIDIA (`prime-run`). |
| `bin/aviso-bateria.sh` | Notificação do desktop quando a bateria chega a 90% carregando (para tirar da tomada) ou cai a 30% (para ligar). Avisa só uma vez por ciclo. |
| `systemd/user/` | Timer do systemd que roda o aviso de bateria a cada minuto, e um serviço que impede o notebook de suspender (`systemd-inhibit`). |
| `dolphin-emu/` | Perfis de controle do emulador Dolphin para *Zelda: Skyward Sword* (Wii), explicados abaixo. |
| `applications/dolphin-emu.desktop` | Atalho do Dolphin que abre o emulador na GPU NVIDIA. Na Intel, o jogo travava a GPU (`i915 GPU hang`). |
| `sistema/` | Guia da instalação manual e configurações do sistema (`/etc`): GRUB, mkinitcpio, pacman, idioma e teclado ABNT2, animação de boot (Plymouth) e tela de login (SDDM). |
| `pacotes/` | Lista dos pacotes instalados: `oficiais.txt` (pacman) e `aur.txt` (AUR, via `yay`). |

## Instalação

```bash
git clone https://github.com/Girardi52/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
systemctl --user enable --now aviso-bateria.timer
```

O `install.sh` cria links simbólicos na home. Se já existir um arquivo no lugar, ele é renomeado para `.bak` antes.

Para reinstalar os pacotes:

```bash
sudo pacman -S --needed - < pacotes/oficiais.txt
yay -S --needed - < pacotes/aur.txt
```

## Perfis do Skyward Sword no Dolphin

O jogo foi feito para Wii Remote + Nunchuk com sensor de movimento. Os perfis traduzem os golpes de espada, a mira e a inclinação para controle comum ou teclado, usando as expressões de mapeamento do Dolphin (`&`, `|`, `!`, `^`, `smooth()`).

| Perfil | Controle | Ideia principal |
|---|---|---|
| `SkywardSword-DS4.ini` | DualShock 4 | Analógico esquerdo = espada; segurar ○ ou L1 transforma o analógico em ponteiro (○ linear para menus, L1 com curva quadrática para mirar). |
| `SkywardSword-DS4-Video.ini` | DualShock 4 | Analógico direito sempre como ponteiro; R1 + analógico direito = golpes de espada; esquerdo só para andar. |
| `SkywardSword-DS4-Espada.ini` | DualShock 4 | O anterior com ponteiro menos sensível (para desenhar círculos) e `Tilt/Backward = smooth(...)`, que levanta a espada na hora e abaixa devagar. Assim o *Skyward Strike* carrega e solta na horizontal. |
| `SkywardSword-Xbox.ini` | Controle Xbox (Bluetooth) | Mesmo layout do primeiro perfil de DS4. |
| `SkywardSword-Teclado.ini` | Teclado e mouse | Mouse = ponteiro; teclas = golpes; teclado numérico = inclinação. |
| `SkywardSword-Teclado-Voo.ini` | Teclado | Inclinação suavizada (`smooth`) para o pássaro não ficar batendo asa ao virar; funciona com Num Lock ligado ou desligado. |

Para usar: Dolphin → Controles → Wii Remote 1 → Configurar → Perfil → Carregar.

## Notas

- Notebook híbrido: jogos e emuladores rodam com `prime-run` para usar a NVIDIA.
- O espelhamento do tablet Android no PC é feito com `scrcpy` por depuração ADB sem fio (`adb pair` / `adb connect`).
