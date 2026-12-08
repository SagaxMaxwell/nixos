device=$1
top=$RUNTIME_DIRECTORY

mount -i -t bcachefs "$device" "$top"
trap 'umount "$top"' EXIT

test -d "$top/root"
test ! -L "$top/root"

test ! -L "$top/root-reset"

if [[ -e "$top/root-reset" ]]; then
  bcachefs subvolume delete "$top/root-reset"
fi

bcachefs subvolume create "$top/root-reset"
mv --exchange --no-copy -T "$top/root-reset" "$top/root"
bcachefs subvolume delete "$top/root-reset"

umount "$top"
trap - EXIT
