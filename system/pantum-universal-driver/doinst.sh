config() {
  NEW="$1"
  OLD="${NEW##*/}"
  OLD="${OLD%.new}"
  OLD="${NEW%/*}/${OLD#.}"
  if [ ! -e "$OLD" ] && [ ! -L "$OLD" ]; then
    mv "$NEW" "$OLD"
  elif cmp -s "$OLD" "$NEW"; then
    rm -f "$NEW"
  fi
}

for backend in pantum6500 pantum_bm2400 pantum_bm4200 pantum_bm5200 \
    pantum_bm5230 pantum_mfp; do
  config "etc/sane.d/$backend.conf.new"
done

config etc/sane.d/dll.d/.pantum-universal-driver.new
