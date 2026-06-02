### Clone or Copy Web :

```
# Author  : @ALIF101XL
# License : MIT Indonesia
# Focus   : eLearning
```

```
wget --mirror \
--convert-links \
--adjust-extension \
--page-requisites \
--span-hosts \
--domains = "$domains_list" \
--restrict-file-names = windows \
--no-parent \
--no-check-certificate \
--user-agent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/125.0 Safari/537.36" \
--execute robots = off \
--directory-prefix = "$output_dir" \
"$input"
```