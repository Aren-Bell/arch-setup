# Instalasi dan pemulihan

Upgrade dan instalasi paket telah selesai dari terminal pengguna. PipeWire dan WirePlumber sudah dijalankan di sesi pengguna. Konfigurasi Xfce baru diterapkan untuk akun pengguna dan tersedia di `configs/xfce4/`. Konfigurasi lama untuk kanal tersebut belum ada sehingga tidak perlu dicadangkan. Preset Zen dari repo sudah dipasang dari terminal pengguna dan pembuatan UKI berhasil.

## Persiapan dari terminal MATE

Jalankan `sudo -v` dan ketik password langsung saat diminta. Lakukan tahap jaringan dari konsol VirtualBox agar pemulihan tetap dapat dilakukan jika koneksi terputus. Periksa konfigurasi repositori dan berita Arch sebelum upgrade. Jika konfigurasi VM sudah memiliki repositori eksternal, tinjau transaksi sebelum menyetujuinya. Perintah menggunakan konfigurasi pacman yang berlaku dan menargetkan paket tambahan dari `extra`. Jika transaksi menawarkan unduhan dari repositori eksternal, batalkan dan tinjau dulu.

Buat cadangan privat sebelum transaksi paket atau edit konfigurasi. Simpan nilai lokasi yang dicetak. Perintah Linux di blok ini dijalankan dengan Bash.

```bash
backup_dir=$(sudo mktemp -d /root/arch-setup.XXXXXXXX) &&
  sudo cp -a --parents /etc/pacman.conf /etc/mkinitcpio.conf /etc/mkinitcpio.d /etc/systemd/network /etc/resolv.conf /boot/EFI/Linux/arch-linux.efi /boot/loader "$backup_dir" &&
  printf '%s\n' "$backup_dir"
```

Cadangkan juga file yang memang ada sebelum mengeditnya, misalnya `/etc/kernel/cmdline`, `/etc/cmdline.d`, `/etc/NetworkManager/conf.d` atau konfigurasi Xfce yang sudah ada. Gunakan cara yang sama untuk file sistem. Simpan pendataan paket dan versi sebelum upgrade dengan `pacman -Q` ke lokasi privat. Cadangan konfigurasi dan UKI tidak mengembalikan seluruh transaksi paket. UKI yang lebih lama juga mungkin memerlukan paket `linux` dengan versi modul yang cocok. Untuk pemulihan seluruh VM, pengguna dapat mengambil snapshot VirtualBox sebelum transaksi.

```bash
mapfile -t setup_packages < "$HOME/arch-setup/packages/official.txt"
if (( ${#setup_packages[@]} > 0 )); then
  sudo pacman -Syu --needed "${setup_packages[@]}"
fi
```

## Kernel Zen di systemd-boot

Paket linux-zen sudah terpasang dan parameter root pada `/etc/kernel/cmdline` cocok dengan kernel yang berjalan. Paket saat ini menghasilkan initramfs terpisah. Pasang preset di bawah untuk menghasilkan UKI Zen di lokasi yang dipindai systemd-boot. Blok ini memeriksa ESP dan UKI Arch lama, lalu menyimpan salinan preset yang dibuat pacman sebelum menggantinya.

```bash
findmnt --mountpoint /boot -n -o FSTYPE | grep -qx vfat &&
  sudo test -s /boot/EFI/Linux/arch-linux.efi &&
  zen_backup=$(sudo mktemp -d /root/arch-zen.XXXXXXXX) &&
  sudo cp -a -- /etc/mkinitcpio.d/linux-zen.preset "$zen_backup/" &&
  printf 'Cadangan preset Zen %s\n' "$zen_backup" &&
  sudo install -m 0644 "$HOME/arch-setup/configs/mkinitcpio.d/linux-zen.preset" /etc/mkinitcpio.d/linux-zen.preset &&
  sudo mkinitcpio -p linux-zen &&
  sudo bootctl list
```

Konfirmasi dua entri yang valid. Modul `vboxguest` bawaan terverifikasi untuk rilis Zen yang dipasang. Paket header diperlukan bila modul eksternal harus dibangun. Untuk memulihkan preset sebelum percobaan boot, gunakan `sudo cp -a -- "$zen_backup/linux-zen.preset" /etc/mkinitcpio.d/linux-zen.preset` dari terminal yang sama. Jika UKI Zen sudah sempat terbentuk, pulihkan default ke Arch dan pindahkan UKI Zen ke cadangan dari sesi Arch setelah memastikan kernel Zen tidak sedang digunakan.

Karena output awal menandai Zen sebagai default berdasarkan pemilihan systemd-boot, tetapkan dulu `sudo bootctl set-default arch-linux.efi` sebagai cadangan. Setelah itu jalankan `sudo bootctl set-oneshot arch-linux-zen.efi` untuk menguji Zen pada satu boot, lalu reboot secara manual. Setelah Zen lulus verifikasi, jadikan default lewat `sudo bootctl set-default arch-linux-zen.efi`. Jika Zen gagal, pilih entri Arch sebelumnya dari menu systemd-boot. Atur kembali default ke `arch-linux.efi` bila perlu. Rujukan [UKI Arch](https://wiki.archlinux.org/title/Unified_kernel_image) dan [systemd-boot](https://wiki.archlinux.org/title/Systemd-boot).

## NetworkManager dan iwd

Jalankan dari terminal lokal VM. Konfigurasi sistem saat audit menggunakan systemd-networkd, systemd-resolved dan Ethernet `enp0s3`. Cari nama interface Ethernet pada baris default dari `ip route show default` atau di `ip -br link`. Di VM awal namanya `enp0s3`. Dua contoh konfigurasi memakai iwd untuk Wi-Fi dan mempertahankan systemd-resolved untuk DNS. NetworkManager menjalankan iwd sesuai kebutuhan. Jangan mengaktifkan iwd sendiri.

Siapkan profil DHCP dan konfigurasi sebelum menghentikan networkd. Blok berhenti jika salah satu tujuan sudah ada. Cadangkan dan tinjau file yang bentrok sebelum melanjutkan.

```bash
arch_ethernet=enp0s3  # Ganti dengan nama interface di VM ini jika berbeda.
nm_source="$HOME/arch-setup/configs/NetworkManager/conf.d"
nm_conf=/etc/NetworkManager/conf.d
nm_profile=/etc/NetworkManager/system-connections/arch-setup-ethernet.nmconnection

ip link show dev "$arch_ethernet" >/dev/null &&
  sudo test ! -e "$nm_conf/10-wifi-backend.conf" &&
  sudo test ! -e "$nm_conf/20-dns.conf" &&
  sudo test ! -e "$nm_profile" &&
  nm_tmp=$(mktemp) &&
  nmcli --offline connection add type ethernet ifname "$arch_ethernet" \
    con-name 'VirtualBox Ethernet' ipv4.method auto ipv6.method auto > "$nm_tmp" &&
  sudo install -m 0600 "$nm_tmp" "$nm_profile" &&
  rm -- "$nm_tmp" &&
  sudo install -m 0644 -t "$nm_conf" "$nm_source/10-wifi-backend.conf" "$nm_source/20-dns.conf"
```

Setelah persiapan sukses, jalankan blok berikut di terminal yang sama. Hentikan networkd dan empat soket aktivasi yang dideklarasikan oleh layanan, lalu periksa bahwa semuanya berhenti sebelum memulai NetworkManager. Percobaan dengan dua soket mengembalikan status job dibatalkan dan rollback mengembalikan koneksi jaringan lama. Status enablement lama masih dipertahankan selama pengujian.

```bash
networkd_units=(
  systemd-networkd.service
  systemd-networkd.socket
  systemd-networkd-varlink.socket
  systemd-networkd-varlink-metrics.socket
  systemd-networkd-resolve-hook.socket
)

if ip link show dev "${arch_ethernet:?Atur nama interface Ethernet yang dipakai saat menyiapkan profil}" >/dev/null &&
   sudo test -s /etc/NetworkManager/system-connections/arch-setup-ethernet.nmconnection &&
   sudo systemctl stop "${networkd_units[@]}" &&
   ! systemctl is-active --quiet "${networkd_units[@]}" &&
   sudo systemctl start NetworkManager.service &&
   sudo nmcli --wait 30 connection up id 'VirtualBox Ethernet' ifname "$arch_ethernet" &&
   resolvectl query archlinux.org &&
   curl -fsS --max-time 10 -o /dev/null -w 'HTTPS %{http_code}\n' https://archlinux.org/
then
  echo 'NetworkManager berhasil.'
else
  sudo systemctl stop NetworkManager.service &&
    sudo systemctl start "${networkd_units[@]}"
fi
```

Setelah HTTPS lulus, ubah layanan yang aktif saat boot.

```bash
sudo systemctl disable systemd-networkd.service &&
  sudo systemctl enable NetworkManager.service
```

Jika harus kembali setelah perubahan enablement, jalankan `sudo systemctl disable --now NetworkManager.service`, lalu `sudo systemctl enable --now systemd-networkd.service`. Unit paket menyertakan soketnya melalui pengaturan `Also=`. File `.network` dan symlink resolver lama tetap tersedia. [NetworkManager di ArchWiki](https://wiki.archlinux.org/title/NetworkManager).

## Migrasi root ke Btrfs

Pada VM pengujian, partisi ext4 lama diperkecil secara offline. Sistem dipindahkan ke subvolume `@` pada partisi Btrfs baru di disk yang sama. Partisi ext4 lama tetap tersedia. EFI di `/boot` dipakai bersama, dengan UKI terpisah untuk root Btrfs bernama `arch-linux-zen-btrfs.efi`.

Snapshot pertama disimpan di `/.snapshots/root-pertama` dan bersifat read-only. Direktori `/home` berada di subvolume root. Partisi EFI di `/boot` berada di luar cakupan snapshot. Lihat [hasil verifikasi](verification.md#btrfs-dan-snapshot).

## Audio, Bluetooth dan Docker

- Dari sesi pengguna, periksa unit PulseAudio dan PipeWire yang aktif. Setelah stack baru terpasang, jalankan `systemctl --user start pipewire.socket pipewire-pulse.socket wireplumber.service`, periksa `wpctl status`, lalu uji keluaran lewat Pavucontrol dan MPV. Pastikan satu server PulseAudio aktif sebelum mengubah pengaturan startup.
- Jalankan `sudo systemctl enable --now bluetooth.service` setelah paket terpasang. Cek pengontrol dengan `bluetoothctl list`. Gunakan Blueman dari sesi desktop saat adaptor terlihat.
- Jalankan `sudo systemctl enable --now docker.service` setelah paket terpasang. Uji daemon tanpa menarik image dengan `sudo docker info`. Gunakan `sudo` untuk Docker administratif. Keanggotaan grup `docker` memberi akses setara root dan masih belum diminta. Uji `mise --version` sebelum mengatur integrasi shell per pengguna.

## Postman

Postman 12.39.6 untuk Linux x64 dipasang atas persetujuan pengguna dari [arsip resmi vendor](https://dl.pstmn.io/download/latest/linux64). Aplikasi berada di `~/.local/opt/Postman` dan launchernya di `~/.local/share/applications/postman.desktop`. Instalasi berjalan dengan hak pengguna biasa. Untuk memindahkan instalasi dari menu, tutup Postman lalu pindahkan kedua lokasi tersebut ke tempat cadangan di luar repo. Data aplikasi di direktori konfigurasi pengguna dapat disimpan untuk pemulihan.

## Performa desktop

Xorg melaporkan renderer software llvmpipe pada VMSVGA. Compositor Xfce dimatikan sebagai uji untuk mengurangi beban grafis. Pemutaran Firefox belum diukur ulang. Kembalikan pengaturan semula dengan `xfconf-query -c xfwm4 -p /general/use_compositing -s true`.
