#!/usr/bin/env bash
# Author  : @ALIF101XL
# License : MIT Indonesia
# Focus   : eLearning IT

set -euo pipefail

read -r -p "Masukkan Domain atau URL : " input

# Jika input kosong, keluar
if [[ -z "${input// /}" ]]; then
  echo "Input kosong. Keluar."
  exit 1
fi

# Normalisasi input: hapus skema (http(s)://) dan trailing path -> dapat domain saja
# Contoh: https://sub.example.com/path -> sub.example.com
domain=$(echo "$input" | sed -E 's~^[[:space:]]*~~; s~https?://~~i; s~/.*~~; s~[:/]+$~~')

# Jika user memasukkan sesuatu seperti "example.com/path" this still works
# Pastikan domain tidak kosong setelah pembersihan
if [[ -z "$domain" ]]; then
  echo "Gagal mengambil domain dari input: $input"
  exit 2
fi

# Minta domain tambahan (jika ada)
read -r -p "Tambahkan domain/subdomain lain (comma-separated) atau tekan Enter untuk lewati: " extra

# Gabungkan domain utama dan ekstra (jika ada)
if [[ -n "${extra// /}" ]]; then
  # Hapus spasi di sekitar koma dan di awal/akhir
  extra_clean=$(echo "$extra" | sed -E 's/[[:space:]]*,[[:space:]]*/,/g; s/^[[:space:]]+//; s/[[:space:]]+$//')
  domains_list="${domain},${extra_clean}"
else
  domains_list="${domain}"
fi

# Nama folder output berdasarkan domain utama
output_dir="${domain}-mirror"

# Tampilkan ringkasan sebelum mulai
echo
echo "=> Domain utama : $domain"
echo "=> Domains (untuk --domains) : $domains_list"
echo "=> URL start (yang akan diambil) : ${input}"
echo "=> Output folder : $output_dir"
echo

read -r -p "Mulai proses clone? (y/N): " confirm
confirm=${confirm:-N}
if [[ ! "$confirm" =~ ^([yY][eE][sS]|[yY])$ ]]; then
  echo "Dibatalkan oleh pengguna."
  exit 0
fi

# Jalankan wget dengan opsi lengkap
wget --mirror \
     --convert-links \
     --adjust-extension \
     --page-requisites \
     --span-hosts \
     --domains="$domains_list" \
     --restrict-file-names=windows \
     --no-parent \
     --no-check-certificate \
     --user-agent="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0 Safari/537.36" \
     --execute robots=off \
     --directory-prefix="$output_dir" \
     "$input"

echo
echo "=============================="
echo "✅ Clone selesai!"
echo "📂 Hasil disimpan di: $output_dir/"
echo "Catatan: Jika situs heavy-JS (SPA), hasil mungkin tidak penuh."
echo "=============================="
