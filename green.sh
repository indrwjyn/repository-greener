#!/usr/bin/env bash
# green.sh : isi activity log lalu commit dengan tanggal tertentu.
# Membutuhkan GNU date (Linux, Git Bash, WSL). Di macOS pakai gdate dari coreutils.
set -euo pipefail

DAYS=7
PER_DAY=1
MAX_PER_DAY=4
NATURAL=0
WEEKDAYS_ONLY=0
PUSH=0
DRY_RUN=0
START=""
END=""
BRANCH="main"
NAME=""
EMAIL=""
MESSAGE="chore(log): {date} #{n}"

usage() {
  cat << 'USAGE'
Pemakaian: ./green.sh [opsi]
  -d, --days N        jumlah hari ke belakang sampai hari ini (default 7)
  -p, --per-day N     commit per hari, 1 sampai 50 (default 1)
      --natural       jumlah commit acak per hari (0 sampai --max-per-day)
      --max-per-day N batas untuk --natural (default 4)
  -s, --start DATE    tanggal mulai YYYY-MM-DD (menimpa --days)
  -e, --end DATE      tanggal akhir YYYY-MM-DD (default hari ini)
      --weekdays-only lewati Sabtu dan Minggu
      --branch NAME   branch tujuan (default main)
      --name NAME     set user.name lokal
      --email EMAIL   set user.email lokal (harus email terverifikasi di GitHub)
      --message TEXT  template pesan, placeholder {date} {time} {n}
      --push          push ke origin setelah selesai
      --dry-run       tampilkan rencana tanpa mengubah apa pun
  -h, --help          bantuan
USAGE
}

die() { echo "Error: $*" >&2; exit 1; }
is_int() { [[ "$1" =~ ^[0-9]+$ ]]; }
is_date() { [[ "$1" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] && date -d "$1" +%F >/dev/null 2>&1; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    -d|--days) DAYS="${2:?}"; shift 2 ;;
    -p|--per-day) PER_DAY="${2:?}"; shift 2 ;;
    --natural) NATURAL=1; shift ;;
    --max-per-day) MAX_PER_DAY="${2:?}"; shift 2 ;;
    -s|--start) START="${2:?}"; shift 2 ;;
    -e|--end) END="${2:?}"; shift 2 ;;
    --weekdays-only) WEEKDAYS_ONLY=1; shift ;;
    --branch) BRANCH="${2:?}"; shift 2 ;;
    --name) NAME="${2:?}"; shift 2 ;;
    --email) EMAIL="${2:?}"; shift 2 ;;
    --message) MESSAGE="${2:?}"; shift 2 ;;
    --push) PUSH=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) usage; die "opsi tidak dikenal: $1" ;;
  esac
done

is_int "$DAYS" && (( DAYS >= 1 )) || die "--days harus bilangan bulat >= 1"
is_int "$PER_DAY" && (( PER_DAY >= 1 && PER_DAY <= 50 )) || die "--per-day harus 1 sampai 50"
is_int "$MAX_PER_DAY" && (( MAX_PER_DAY >= 1 && MAX_PER_DAY <= 50 )) || die "--max-per-day harus 1 sampai 50"

TODAY="$(date +%F)"
END="${END:-$TODAY}"
is_date "$END" || die "format --end salah"
if [[ -n "$START" ]]; then
  is_date "$START" || die "format --start salah"
else
  START="$(date -d "$END -$((DAYS - 1)) day" +%F)"
fi
[[ "$END" > "$TODAY" ]] && die "tanggal akhir tidak boleh di masa depan"
[[ "$START" > "$END" ]] && die "tanggal mulai harus sebelum tanggal akhir"

if (( DRY_RUN == 0 )); then
  git rev-parse --is-inside-work-tree >/dev/null 2>&1 || die "jalankan di dalam repo git"
  [[ -n "$NAME" ]] && git config user.name "$NAME"
  [[ -n "$EMAIL" ]] && git config user.email "$EMAIL"
  [[ -n "$(git config user.email || true)" ]] || die "user.email belum diset, pakai --email"
  git checkout -q "$BRANCH" 2>/dev/null || git checkout -q -b "$BRANCH"
  mkdir -p activity
fi

TZ_OFFSET="$(date +%z)"

commits_for_day() {
  local dow="$1"   # 1 = Senin ... 7 = Minggu
  if (( NATURAL == 0 )); then echo "$PER_DAY"; return; fi
  local r=$(( RANDOM % 100 ))
  if (( dow >= 6 )); then
    (( r < 65 )) && echo 0 || echo 1
  else
    if   (( r < 15 )); then echo 0
    elif (( r < 60 )); then echo 1
    elif (( r < 85 )); then echo 2
    else echo $(( 1 + RANDOM % MAX_PER_DAY )); fi
  fi | awk -v m="$MAX_PER_DAY" '{ print ($1 > m ? m : $1) }'
}

total=0
cur="$START"
while [[ ! "$cur" > "$END" ]]; do
  dow="$(date -d "$cur" +%u)"
  if (( WEEKDAYS_ONLY == 1 && dow >= 6 )); then
    cur="$(date -d "$cur +1 day" +%F)"; continue
  fi
  count="$(commits_for_day "$dow")"
  for (( n = 1; n <= count; n++ )); do
    if [[ "$cur" == "$TODAY" ]]; then
      now_h=$(( 10#$(date +%H) ))
      hour=$(( now_h > 0 ? RANDOM % now_h : 0 ))   # hari ini: jam harus sudah lewat
    else
      hour=$(( 9 + RANDOM % 12 ))
    fi
    t="$(printf '%02d:%02d:%02d' "$hour" $(( RANDOM % 60 )) $(( RANDOM % 60 )))"
    stamp="${cur}T${t}${TZ_OFFSET}"
    msg="${MESSAGE//\{date\}/$cur}"; msg="${msg//\{time\}/$t}"; msg="${msg//\{n\}/$n}"
    if (( DRY_RUN == 1 )); then
      echo "[dry-run] $stamp  $msg"
    else
      echo "- $t entry #$n" >> "activity/$cur.md"
      git add "activity/$cur.md"
      GIT_AUTHOR_DATE="$stamp" GIT_COMMITTER_DATE="$stamp" \
        git -c commit.gpgsign=false commit -q -m "$msg"
    fi
    total=$(( total + 1 ))
  done
  cur="$(date -d "$cur +1 day" +%F)"
done

echo "Selesai: $total commit dari $START sampai $END."
if (( PUSH == 1 && DRY_RUN == 0 && total > 0 )); then
  git push origin "$BRANCH"
fi
