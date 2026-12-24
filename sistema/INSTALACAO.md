# Como instalei este Arch Linux

Instalação **manual**, sem `archinstall`: particionamento, `pacstrap`, `chroot` e configuração na mão. Os passos abaixo seguem a ordem real, reconstruída a partir do `/var/log/pacman.log` da máquina (instalação em 9/9/2026). Os arquivos de configuração citados estão em [`etc/`](etc/).

**Máquina:** notebook com SSD NVMe de 512 GB, Intel UHD + NVIDIA RTX 3050 (gráficos híbridos), UEFI.

## 1. Live USB: rede, relógio e teclado

```bash
loadkeys br-abnt2
iwctl                      # só no Wi-Fi: station wlan0 connect <rede>
timedatectl set-ntp true
```

## 2. Particionamento (GPT, UEFI)

| Partição | Tamanho | Tipo | Ponto de montagem |
|---|---|---|---|
| `nvme0n1p1` | 512 MB | EFI (FAT32) | `/boot` |
| `nvme0n1p2` | 8 GB | swap | — |
| `nvme0n1p3` | restante (~468 GB) | ext4 | `/` |

```bash
cfdisk /dev/nvme0n1
mkfs.fat -F32 /dev/nvme0n1p1
mkswap /dev/nvme0n1p2 && swapon /dev/nvme0n1p2
mkfs.ext4 /dev/nvme0n1p3
mount /dev/nvme0n1p3 /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/boot
```

## 3. Sistema base

```bash
pacstrap -K /mnt base linux linux-firmware
pacstrap /mnt base-devel vim networkmanager
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt
```

## 4. Configuração dentro do chroot

```bash
ln -sf /usr/share/zoneinfo/America/Sao_Paulo /etc/localtime
hwclock --systohc

# etc/locale.gen: en_US.UTF-8 e pt_BR.UTF-8
locale-gen
echo LANG=pt_BR.UTF-8   > /etc/locale.conf
echo KEYMAP=br-abnt2    > /etc/vconsole.conf
echo <hostname>         > /etc/hostname

passwd
useradd -m -G wheel <usuario> && passwd <usuario>
EDITOR=vim visudo                 # liberar o grupo wheel
systemctl enable NetworkManager
```

## 5. Gerenciador de boot (GRUB, UEFI)

```bash
pacman -S grub efibootmgr os-prober
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg
```

Depois: `quiet splash` no `GRUB_CMDLINE_LINUX_DEFAULT` para a animação de boot ([`etc/default/grub`](etc/default/grub)).

## 6. Interface gráfica: KDE Plasma

```bash
pacman -S xorg plasma kde-applications sddm
systemctl enable sddm
```

## 7. Som, Bluetooth e brilho

```bash
pacman -S pipewire pipewire-alsa pipewire-pulse pipewire-jack wireplumber
pacman -S sof-firmware alsa-ucm-conf alsa-firmware   # placa de som do notebook
pacman -S bluez bluez-utils && systemctl enable bluetooth
pacman -S brightnessctl
```

## 8. AUR com `yay`

```bash
pacman -S --needed base-devel git
git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si
```

## 9. NVIDIA e jogos (multilib)

Habilitar o repositório `[multilib]` no [`etc/pacman.conf`](etc/pacman.conf) (também ativei `Color`, `ParallelDownloads = 10` e `ILoveCandy`).

```bash
pacman -S nvidia-dkms nvidia-utils lib32-nvidia-utils nvidia-settings
pacman -S lib32-mesa lib32-vulkan-icd-loader
pacman -S wine winetricks
```

Programas pesados rodam na NVIDIA com `prime-run <programa>`. O resto fica na Intel, que gasta menos bateria.

## 10. Visual do boot e do login

- **Plymouth** com o tema [Arch Wireframe](https://github.com/dreamsmasher/Arch-Wireframe-Plymouth-Theme) ([`etc/plymouth/plymouthd.conf`](etc/plymouth/plymouthd.conf)). O hook `plymouth` vai em [`etc/mkinitcpio.conf`](etc/mkinitcpio.conf), que usa initramfs baseado em systemd (`systemd`, `sd-vconsole`). Depois de editar: `mkinitcpio -P`.
- [`plymouth-espera.service`](etc/systemd/system/plymouth-espera.service): serviço meu que segura a animação de boot na tela até apertar uma tecla (máximo de 20 s).
- **SDDM** com o tema `sddm-astronaut-theme` (AUR), variante *post-apocalyptic hacker* ([`etc/sddm.conf.d/theme.conf`](etc/sddm.conf.d/theme.conf)).

## 11. Terminal

```bash
pacman -S starship fastfetch
```

A configuração do bash está em [`../bash/`](../bash/).

## Pendências que ficaram

- O hook `microcode` está no `mkinitcpio.conf`, mas o pacote `intel-ucode` nunca foi instalado. Numa reinstalação: `pacman -S intel-ucode` e `mkinitcpio -P`.
- Com só 7,5 GB de RAM, vale configurar `zram-generator`.
