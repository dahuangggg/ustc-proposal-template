#!/bin/sh
# 回归测试：分别用仓库里的 content.tex（blank）及压力文档的干净版和标注版编译 main.tex。
# 用法：sh tests/run.sh        编译结果在 tests/build/<用例>/main.pdf
# 编译出错、日志中出现模板警告（Package kt Warning）或内容冲出页面（Overfull \vbox）时判为失败。
# 本机和 fonts/ 都没有宋体、黑体、楷体、Times New Roman 时，用 tests/fandol/ 中的 Fandol 和 TeX Live 的
# TeX Gyre Termes 顶替，只为让编译通过（例如在 CI 上），版面与正式字体会有出入。
# 设置 KT_TEST_SUBSTITUTE=1 可强制使用顶替字体。
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
build="$root/tests/build"
status=0

link_font() { # 目标文件名 顶替字体
  if [ -z "${KT_TEST_SUBSTITUTE:-}" ] && [ -e "$root/fonts/$1" ]; then
    ln -sf "$root/fonts/$1" "$dir/fonts/$1"
  else
    if [ -f "$root/tests/fandol/$2" ]; then
      sub="$root/tests/fandol/$2"
    else
      sub=$(kpsewhich "$2" || true)
    fi
    if [ -n "$sub" ]; then
      # 保留 OTF 原始扩展名，避免 XeTeX 把替代字体当作 TTC 字体集合加载。
      ln -sf "$sub" "$dir/fonts/$2"
      sed "s/$1/$2/g" "$dir/main.tex" > "$dir/main.tex.tmp"
      mv "$dir/main.tex.tmp" "$dir/main.tex"
    fi
  fi
}

prepare() { # 用例名
  dir="$build/$1"
  mkdir -p "$dir/fonts"
  cp "$root/main.tex" "$root/.latexmkrc" "$dir/"
  if [ -d "$root/figures" ]; then ln -sfn "$root/figures" "$dir/figures"; fi
  if [ -d "$root/signatures" ]; then ln -sfn "$root/signatures" "$dir/signatures"; fi
  ln -sf "$root/fonts/STXINGKA.ttf" "$dir/fonts/STXINGKA.ttf"
  if [ -n "${KT_TEST_SUBSTITUTE:-}" ]; then
    # 显式测试替代字体时跳过系统字体探测，仅修改测试目录中的副本。
    sed -E 's/\\IfFontExistsTF\{(Times New Roman|SimSun|SimHei|KaiTi)\}/\\csname @secondoftwo\\endcsname/g' "$dir/main.tex" > "$dir/main.tex.tmp"
    mv "$dir/main.tex.tmp" "$dir/main.tex"
  fi
  link_font Simsun.ttc FandolSong-Regular.otf
  link_font SimHei.ttf FandolHei-Regular.otf
  link_font Kaiti.ttf FandolKai-Regular.otf
  link_font times.ttf texgyretermes-regular.otf
  link_font timesbd.ttf texgyretermes-bold.otf
  link_font timesi.ttf texgyretermes-italic.otf
  link_font timesbi.ttf texgyretermes-bolditalic.otf
}

compile() { # 用例名
  dir="$build/$1"
  if (cd "$dir" && latexmk -gg -interaction=nonstopmode -halt-on-error main.tex >build.out 2>&1); then
    pages=$(sed -n 's/^Output written on .*(\([0-9]*\) pages.*/\1/p' "$dir/main.log" | tail -1)
    if grep -E 'Package kt Warning|Overfull \\vbox' "$dir/main.log"; then
      echo "FAIL $1：日志中有上述警告"; status=1
    else
      echo "ok   $1：${pages} 页"
    fi
  else
    echo "FAIL $1：编译出错，见 $dir/main.log"; grep -A3 '^! ' "$dir/main.log" | head -20 || true
    status=1
  fi
}

prepare blank
cp "$root/content.tex" "$root/references.bib" "$build/blank/"
compile blank

prepare stress
python3 "$root/tests/gen_stress.py" "$root" "$build/stress"
printf '\n%s\n' '\providecommand{\showrevisions}{}\renewcommand{\showrevisions}{否}' >> "$build/stress/content.tex"
compile stress

prepare marked
cp "$build/stress/content.tex" "$build/stress/references.bib" "$build/marked/"
printf '%s\n' '\renewcommand{\showrevisions}{是}' >> "$build/marked/content.tex"
compile marked

if [ "$status" = 0 ]; then
  python3 - "$build" <<'CHECK'
import re
import sys
from pathlib import Path

def positions(case):
    path = Path(sys.argv[1], case)
    aux = (path / "main.aux").read_text()
    labels = dict(re.findall(r"\\newlabel\{([^}]+)\}\{\{[^}]*\}\{(\d+)\}", aux))
    first, last, figure = (int(labels[k]) for k in ("tab:continued", "row:last", "fig:deferred"))
    assert first < last <= figure, (case, first, last, figure)
    pages = re.search(r"Output written on .*?\((\d+) pages", (path / "main.log").read_text()).group(1)
    return first, last, figure, pages

assert positions("stress") == positions("marked"), "修订标注改变了测试文档的分页"
CHECK
fi

exit $status
