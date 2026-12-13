#!/system/bin/sh
# PHTM_OKI_RESUKISU 刷前体检（只读，不改任何分区）
# 用法：sh phtm_precheck.sh

say(){ echo; echo "== $* =="; }

say 机型与系统
echo "厂商  : $(getprop ro.product.manufacturer)"
echo "型号  : $(getprop ro.product.model)"
echo "设备  : $(getprop ro.product.device)"
echo "平台  : $(getprop ro.board.platform)"
echo "Android: $(getprop ro.build.version.release)  patch=$(getprop ro.build.version.security_patch)"
echo "槽位  : ${ro_boot_slot:-$(getprop ro.boot.slot_suffix)}"
echo "解锁态: $(getprop ro.boot.verifiedbootstate) / flash.locked=$(getprop ro.boot.flash.locked)"

say 内核
uname -a
echo "release: $(uname -r)"

say 目标匹配
PLAT=$(getprop ro.board.platform)
case "$PLAT" in
  sm8750*) echo "OK: 平台是 sm8750" ;;
  *) echo "!! 平台是 $PLAT，不是 sm8750 —— 这包标称 sm8750，刷前确认来源" ;;
esac
REL=$(uname -r)
case "$REL" in
  6.6.*) echo "OK: 内核 6.6.x，能过 AK3 的 GKI 门闸" ;;
  *) echo "!! 内核 $REL 不是 6.6.x，AK3 可能直接 abort" ;;
esac

say boot 分区
for p in boot init_boot vendor_boot vendor_dlkm; do
  for f in /dev/block/by-name/${p} /dev/block/by-name/${p}_a /dev/block/by-name/${p}_b; do
    [ -e "$f" ] && echo "$f  $(blockdev --getsize64 "$f" 2>/dev/null) bytes"
  done
done

say vendor 模块 vermagic 抽样
n=0
for f in /vendor/lib/modules/*.ko; do
  [ -e "$f" ] || continue
  v=$(grep -a -m1 -o "vermagic=[^ ]*" "$f" 2>/dev/null)
  [ -n "$v" ] && echo "$(basename "$f"): $v"
  n=$((n+1)); [ "$n" -ge 5 ] && break
done
[ "$n" -eq 0 ] && echo "(没读到 /vendor/lib/modules/*.ko)"

say 现有 root / 管理器
pm list packages 2>/dev/null | grep -Ei 'kernelsu|sukisu|resukisu|kpatch|apatch|magisk' || echo "(没装 KSU/Magisk 系管理器)"
[ -d /data/adb/ksu ] && echo "存在 /data/adb/ksu（已有 KSU 配置）"
[ -d /data/adb/magisk ] && echo "存在 /data/adb/magisk（已有 Magisk）"
command -v su >/dev/null 2>&1 && echo "su: $(command -v su)" || echo "su: 无"

say 备份空间
df -h /data 2>/dev/null | tail -1

say 提醒
echo "1) 确认平台 sm8750 + Android 15 再刷，包内不校验机型"
echo "2) 先 dd 备份当前槽 boot"
echo "3) 刷完检查 dmesg 里的 version magic / Unknown symbol"
