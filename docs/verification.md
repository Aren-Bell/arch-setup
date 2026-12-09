# Verifikasi

## Hasil aktual

- Ethernet virtual memperoleh alamat DHCP dan rute default lewat systemd-networkd.
- Resolusi `archlinux.org` berhasil. Permintaan HTTPS ke situs Arch mendapat status 200.
- LightDM, MATE/X11, systemd-resolved dan vboxservice terdeteksi aktif. Proses VBoxClient untuk clipboard berjalan sebagai pengguna desktop.
- Setelah instalasi, PipeWire dan WirePlumber aktif untuk akun pengguna. Antarmuka PulseAudio berbasis PipeWire melaporkan output stereo analog AC’97. Bluetooth belum diuji dengan adaptor.
- Pacman selesai memasang target, termasuk backend Qt Multimedia FFmpeg. Docker dan mise dapat menampilkan versi. Pengguna mengonfirmasi daemon Docker merespons lewat `sudo docker info` dengan versi 29.10.1. Layanan Docker aktif dan diaktifkan saat boot. Akun pengguna belum menjadi anggota grup docker. Layanan Bluetooth diaktifkan saat boot, masih inaktif tanpa adaptor.
- Boot percobaan berhasil dengan kernel `7.3.7-zen1-1-zen` dan entri aktif `arch-linux-zen.efi`. Kedua entri UKI memiliki parameter root yang sama. Modul vboxguest, vboxsf dan vboxvideo termuat, vboxservice aktif, dan proses clipboard berjalan sebagai pengguna desktop setelah reboot. Ethernet tetap mendapat rute default via systemd-networkd, HTTPS ke archlinux.org mengembalikan status 200, dan output analog PipeWire terdeteksi.
- Pengguna berhasil login ke Xfce/X11. Proses panel, xfwm4, xfdesktop dan nm-applet terdeteksi. Xfconf melaporkan panel atas, dock bawah, Adwaita-dark, Papirus-Dark dan Noto Sans 10. Keempat launcher terbentuk dan memiliki perintah yang sesuai. Tampilan fisik belum dikonfirmasi.

- Setelah peralihan, profil NetworkManager `VirtualBox Ethernet` berhasil aktif pada `enp0s3`. DNS mengembalikan alamat IPv4 dan IPv6 melalui resolver VM, dan permintaan HTTPS kembali 200. Unit networkd dan keempat soketnya berhenti. NetworkManager dan systemd-resolved diaktifkan saat boot. Networkd dan keempat soketnya dinonaktifkan. Setelah reboot berikutnya, NetworkManager tetap aktif, profil Ethernet tersambung, dan HTTPS kembali memberi status 200.

- Postman 12.39.6 Linux x64 dari vendor terpasang untuk akun pengguna. Semua dependensi ELF ditemukan, launcher lolos validasi, dan proses utama berjalan setelah dibuka dari launcher desktop. Tampilan dan login akun belum diperiksa.

- Pengguna mengonfirmasi clipboard dari Windows ke guest dan keluaran suara berfungsi. PipeWire menyediakan input mikrofon virtual, dengan profil Analog Stereo Duplex dan mute nonaktif. Pengguna mengonfirmasi input mikrofon berfungsi melalui uji rekaman. Tidak ada adaptor Bluetooth yang terlihat di guest.

## Btrfs dan snapshot

- Boot ke `arch-linux-zen-btrfs.efi` berhasil dengan Linux Zen. Root terpasang dari `/dev/sda3[/@]` dengan tipe Btrfs, dan partisi ext4 lama masih ada di `/dev/sda2`.
- `/.snapshots` terpasang dari subvolume `@snapshots`. Perintah `btrfs property get -t subvol /.snapshots/root-pertama ro` mengembalikan `ro=true`.
- NetworkManager, Docker, dan VirtualBox Guest Additions aktif setelah boot Btrfs.

## Pemeriksaan setelah perubahan

| Area | Pemeriksaan |
| --- | --- |
| Paket | `pacman -Q` untuk target dalam manifest. Gunakan nama paket tanpa awalan repo saat query lokal. |
| Ethernet dan DNS | `nmcli device status`, `ip route`, `resolvectl query archlinux.org`, dan `curl -I https://archlinux.org/`. |
| Wi-Fi | `nmcli device wifi list` hanya relevan setelah adaptor Wi-Fi terdeteksi di guest. |
| Kernel | Periksa kedua entri lewat `sudo bootctl list`. Setelah reboot manual, `uname -r` harus menunjukkan Zen. Periksa layanan VirtualBox dan modul guest pada kernel ini. |
| Desktop | Pilih sesi Xfce dari LightDM. Uji panel, aplikasi launcher, shortcut, tray jaringan dan pilihan kembali ke MATE. |
| Clipboard | Di host Windows, periksa **Devices → Shared Clipboard → Host to Guest** atau **Bidirectional** jika kedua arah diperlukan. Salin teks uji biasa dari Windows, lalu tempel di editor guest. Uji balik bila Bidirectional dipilih. Jika gagal, periksa status vboxservice, jurnal sesi, autostart dan kecocokan versi Guest Additions dengan host. Jalankan VBoxClient hanya sebagai pengguna grafis. |
| Audio | Periksa `wpctl status` dan `pactl info`, kemudian putar file lokal lewat MPV dan periksa volume di Pavucontrol. |
| Bluetooth | Periksa `bluetoothctl list` dan uji sambungan lewat Blueman setelah adaptor dipassthrough dari host. |
| Aplikasi | Buka Gwenview dengan gambar lokal dan Kitty dari menu. Periksa `git --version`, `gh --version`, `mise --version`, serta `sudo docker info`. |
