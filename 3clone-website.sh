#!/bin/bash

# Meminta input URL atau domain dari pengguna
read -p "Please Input URL Or Domains : " url

# Menjalankan perintah wget dengan opsi yang diberikan
wget -r -np -k "$url"

# Menampilkan pesan setelah selesai
echo "Website Cloning Selesai..!!"

