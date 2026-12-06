# Audit VM

| Area | Temuan |
| --- | --- |
| OS dan akses | Arch Linux, akun pengguna anggota `wheel`. Akses baca di VM menunjukkan PID 1 systemd dan virtualisasi Oracle VirtualBox. Shell yang tersedia bagi Codex tetap memiliki `NoNewPrivs=1`, dan `sudo` menolak mengambil hak root. |
| Hardware | 2 vCPU, RAM 3,8 GiB, VMSVGA, Ethernet Intel 82540EM, audio AC’97. |
| Disk | Disk virtual 60 GiB. `/dev/sda2` ext4 di `/`, sekitar 45 GiB kosong. `/dev/sda1` FAT32 di `/boot`, sekitar 976 MiB kosong. Swap zram 1,9 GiB aktif. |
| Boot | UEFI x64, Secure Boot nonaktif, systemd-boot 262.2. Boot saat audit memakai `arch-linux.efi`. Kernel `7.3.6-arch1-2`. Preset mkinitcpio `linux` menghasilkan UKI `/boot/EFI/Linux/arch-linux.efi`. Direktori ESP tidak dapat dibaca penuh tanpa root. |
| Desktop | LightDM aktif dan diaktifkan saat boot. Sesi lokal MATE pada X11 aktif. Xorg dan Kitty terpasang. Sesi Xfce belum terpasang. |
| Jaringan | `systemd-networkd` dan `systemd-resolved` aktif. `enp0s3` Ethernet virtual mendapat alamat serta rute default lewat DHCP. Hanya Ethernet virtual dan loopback terlihat. `/etc/resolv.conf` menunjuk ke stub systemd-resolved. NetworkManager dan iwd belum terpasang. |
| Audio | Kartu AC’97 terdeteksi ALSA. PipeWire berjalan. WirePlumber dan pipewire-pulse belum terpasang. `pactl info` gagal terhubung. |
| Bluetooth | Layanan tidak aktif dan kelas perangkat Bluetooth tidak terlihat. Pengujian memerlukan adaptor yang diteruskan ke guest. |
| VirtualBox | `virtualbox-guest-utils` 7.2.22-2 terpasang. `vboxservice` aktif dan diaktifkan saat boot. Modul vboxguest, vboxsf dan vboxvideo terlihat. `/dev/vboxuser` tersedia dengan mode 0666. Proses `VBoxClient --clipboard` berjalan sebagai pengguna desktop dan paket memiliki XDG autostart. Arah transfer pada host belum diperiksa. |
| Pengembangan | Vim, Pluma, Nano dan Kitty tersedia. Git dapat dijalankan dari runtime Codex. Paket Git, GitHub CLI, Docker dan mise masuk daftar instalasi resmi. |
