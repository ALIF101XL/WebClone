#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<EOF
Usage: $0 [OPTIONS] <url>
Options:
  -o DIR       Output base directory (default: ./sites)
  -w SEC       Wait seconds between requests (default: 1)
  -r RATE      Limit download rate (e.g. 100k, 1m). Default: none
  -f          Force ignore robots.txt (use with caution)
  -h          Show this help
Example:
  $0 -o ./backups -w 2 https://example.com/some/path
EOF
  exit 1
}

OUT_BASE="./sites"
WAIT="1"
RATE=""
FORCE_ROBOTS=0

while getopts ":o:w:r:fh" opt; do
  case $opt in
    o) OUT_BASE="$OPTARG" ;;
    w) WAIT="$OPTARG" ;;
    r) RATE="$OPTARG" ;;
    f) FORCE_ROBOTS=1 ;;
    h) usage ;;
    *) usage ;;
  esac
done
shift $((OPTIND-1))

if [ $# -lt 1 ]; then
  usage
fi

URL="$1"

# Basic safety/warning
cat <<WARNING
================ WARNING ================
Pastikan kamu memiliki izin untuk meng-clone situs target.
Melakukan crawling atau cloning tanpa izin dapat melanggar hukum/ToS.
This script is for educational / authorized use only.
==========================================
WARNING

# Extract domain (host) from URL
# e.g. https://sub.example.com/path -> sub.example.com
domain=$(echo "$URL" | awk -F/ '{print $3}' | sed 's/:.*$//')
if [ -z "$domain" ]; then
  echo "Gagal ekstrak domain dari URL: $URL"
  exit 2
fi

# Create output directory and cd into it
timestamp=$(date +%Y%m%d-%H%M%S)
outdir="${OUT_BASE%/}/${domain}-${timestamp}"
mkdir -p "$outdir"
cd "$outdir"

echo "Saving site to: $outdir"
echo "Target URL: $URL"
echo "Domain: $domain"

# Build wget options
WGET_OPTS=(
  --recursive            # follow links recursively
  --no-parent            # do not ascend to parent directories
  --convert-links        # convert links for local viewing
  --adjust-extension     # add suitable extensions (e.g. .html)
  --page-requisites      # get all assets (css/js/images) for each page
  --span-hosts=false     # do not span hosts (we'll add --domains instead)
  --domains="$domain"    # restrict to the target domain
  --no-host-directories  # don't create host dir hierarchy (we already use outdir)
  --directory-prefix="." # download into current directory
  --retry-connrefused
  --tries=3
  --wait="$WAIT"
  --random-wait
  --timeout=30
  --show-progress
  --no-verbose
  --trust-server-names
  --output-file="wget-log.txt"
)

# Add rate limit if provided
if [ -n "$RATE" ]; then
  WGET_OPTS+=(--limit-rate="$RATE")
fi

# Respect or ignore robots.txt
if [ "$FORCE_ROBOTS" -eq 1 ]; then
  echo "Robots.txt will be IGNORED (force mode). Use only with authorization."
  WGET_OPTS+=(--execute robots=off)
fi

# Start wget
echo "Running wget with options: ${WGET_OPTS[*]}"
echo "Starting at: $(date)"
wget "${WGET_OPTS[@]}" "$URL"

echo "Done. Download saved under: $outdir"
echo "Wget log: $outdir/wget-log.txt"

