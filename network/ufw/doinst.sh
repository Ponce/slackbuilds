config() {
  NEW="$1"
  OLD="$(dirname $NEW)/$(basename $NEW .new)"
  if [ ! -r $OLD ]; then
    mv $NEW $OLD
  elif [ "$(cat $OLD | md5sum)" = "$(cat $NEW | md5sum)" ]; then
    rm $NEW
  fi
}

config etc/default/ufw.new
config etc/ufw/after.rules.new
config etc/ufw/after6.rules.new
config etc/ufw/before.rules.new
config etc/ufw/before6.rules.new
config etc/ufw/sysctl.conf.new
config etc/ufw/ufw.conf.new
config etc/ufw/user.rules.new
config etc/ufw/user6.rules.new
