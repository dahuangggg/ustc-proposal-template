# 中国科学技术大学专业学位研究生开题报告 LaTeX 模板

本项目为中国科学技术大学专业学位研究生学位申请成果开题报告的 LaTeX 模板，参照 Word 表格整理。填写前请以学院和研究生院的最新要求为准。

## 文件说明

- `content.tex`：填写封面信息、勾选项和报告正文。日常使用主要修改这个文件，写参考文献时还要编辑 `references.bib`。
- `references.bib`：参考文献条目（BibTeX 格式）。
- `main.tex`：页面、字体、表格和分页排版；使用 XeLaTeX 编译此文件，一般无需修改。
- `fonts/`：仓库中只包含封面使用的 `STXINGKA.ttf`（华文行楷），其余字体使用系统或平台已安装的字体。
- `.latexmkrc`：让 `latexmk` 默认使用 XeLaTeX。
- `tests/`：回归测试脚本，修改 `main.tex` 后用来检查排版，见“修改模板后的测试”；填写报告时用不到。

## 在 USTC 在线平台使用

1. 在 GitHub 仓库页面点击 **Code → Download ZIP**，下载项目压缩包。
2. 登录 [USTC 多人协作编辑排版工具](https://latex.ustc.edu.cn/)。
3. 在项目列表选择 **创建新项目 → 上传项目**，选择下载的 ZIP 文件。
4. 打开项目，在左侧 **设置 → 编译器** 中将编译器设为 **XeLaTeX**，主文档选择 `main.tex`。
5. 打开 `content.tex`，根据下文和文件中的说明填写；点击 **重新编译**，在右侧查看或下载 PDF。

更新模板时，如果已经在平台上填写过内容，请先把已填写的 `content.tex` 内容合并到新文件中，再上传覆盖，避免填写内容丢失。新版 `main.tex` 依赖 `references.bib`，从旧版更新时需要把这个文件一并上传，否则编译会报错。

## 填写说明

所有内容都写在 `content.tex` 各命令的花括号里，例如 `\newcommand{\studentname}{张三}`。

### 封面“（样表）”

`\coversample` 默认是 `（样表）`。正式提交时把花括号清空，即 `\newcommand{\coversample}{}`，封面上的“（样表）”会去掉，下方题目和信息栏位置不变。

### 勾选项

在对应命令中填写选项名称即可勾选，名称须与 `content.tex` 注释中列出的**完全一致**（包括全角括号），多个选项用英文逗号分隔，留空则不勾选：

```latex
\newcommand{\studymode}{全日制}
\newcommand{\degreetype}{博士}
\newcommand{\doctorachievement}{软件产品, 其他}
\newcommand{\doctorother}{开源工具链}   % 勾选“其他”时填写具体形式
```

选项名称写错时该项不会被勾选，编译日志中会出现警告并列出可选项。

### 报告正文（二至七节）

- 各节命令中预填了表格原有的提示文本，并标有“提示文本，填写时删除”。**填写时请删除提示文本**，否则它会出现在 PDF 中。
- 段落之间用 `\par` 分隔，每段自动首行缩进两字。
- 边框高度：`\boxlayout` 默认为 `原表`，按原表留出填写空间，内容少时方框下方留白，适合打印后手写补充；改为 `\newcommand{\boxlayout}{紧凑}` 后，边框贴合内容（最少约三行高），各节依次接排，适合电子版提交。
- 小节标题：写成 `\subheading{（一）小节名称}`，顶格加粗，不会单独留在页底。
- 三级标题用 `\subsubheading{1. 研究方法}`，缩进两字、加粗并与下文同页。
- 分项说明用 `\descriptionitem{目标}{说明文字}`，模板添加冒号，续行与说明文字对齐。
- 短段落需要完整排在同一页时用 `\keepparagraph{短段落}`。长段落请保持自然分页。
- 插图（图片文件需一并上传）：

  ```latex
  \begin{figure}\centering\includegraphics[width=0.8\linewidth]{route.png}\caption{技术路线图}\end{figure}
  ```

  图按“图 1　标题”自动编号，当前页放得下时原地排版，放不下时可移到下一页顶部，由后文补上空位；每页顶部最多排一张推迟的图。需要固定位置时使用 `\begin{figure}[H]`。图片文件名建议只用英文字母、数字和下划线。

- 表格：

  - 短表格（不跨页，整体排版，当前页放不下时整表移到下一页）：

    ```latex
    \begin{table}\caption{研究进度安排}\begin{tabular}{|l|l|}\hline 时间 & 内容\\\hline 2026年1月 & 文献调研\\\hline\end{tabular}\end{table}
    ```

  - 常用跨页表格只需填写一次表头。下面的三个参数依次是表题、引用标签和表头行。无需引用时把第二个参数写成 `{}`。

    ```latex
    \begin{reporttable}[4pt]{L{30mm}L{105mm}}
      \tableheader{研究进度安排}{tab:plan}{阶段 & 任务}
      第一阶段 & 文献调研 \\ \tablerowrule
      第二阶段 & 系统设计 \\
    \end{reporttable}
    ```

    `L{宽度}` 表示左对齐、自动换行的定宽列，也可以使用标准列类型。可选参数设置列两侧的留白，省略时每侧为 3pt。行高系数为 1.15。续页自动重复表题和列名，延后的插图等表格结束后再排。正文中用 `表~\ref{tab:plan}` 引用。

  - 需要自定义多行表头或表尾时，仍可直接用 `longtable`（自动分页，首页显示“表 X　表题”，续页通过 `\contcaption{表题}\\` 自动输出“续表 X　表题”并重复横表头，减少页底大片留白）：

    ```latex
    \begin{longtable}{|l|>{\raggedright\arraybackslash}p{90mm}|}
      \caption{核心用例规约表}\\\hline
      \textbf{用例名称} & \textbf{事件流简述}\\\hline
      \endfirsthead
      \contcaption{核心用例规约表}\\\hline
      \textbf{用例名称} & \textbf{事件流简述}\\\hline
      \endhead
      用例一 & 第一行内容\\\hline
      用例二 & 第二行内容\\\hline
    \end{longtable}
    ```

- 网址：写成 `\url{https://...}`，过长时会自动断行。
- 公式：已加载 `amsmath`，可使用 `equation`、`align` 等环境和 `\eqref`。
- 脚注：可直接使用 `\footnote{...}`，脚注内容自然排在引用所在页的底部，边框会自动为脚注让出空间。

### 修订标注

在 `content.tex` 中将 `\showrevisions` 设为 `是`，编译后另存标注版。改回 `否` 再编译即可得到干净版。旧稿未设置该选项时默认关闭。

```latex
\rev{1}{这里是按第一条意见修改的正文。}
\revplain{这段文字只标蓝。}
\subheading{（一）研究方法\revtag{2}}
```

- `\rev` 将正文标蓝，意见编号放在左侧页边。图题、表题、标题和表格内的编号放在行内。只需行内编号时使用 `\revtag`。
- 整张长表标蓝时，在表格外用一对花括号限制颜色范围，如 `{\rvon\begin{reporttable}{...} ... \end{reporttable}}`。
- 行内编号会占用宽度，同一行放多个页边编号可能重叠。提交前请对照两版的换行和分页。

### 参考文献

条目间距默认为 1.2pt。需要收紧时，可在 `content.tex` 中添加 `\newcommand{\refitemsep}{0.4pt}`。

把文献条目写入 `references.bib`，在第二节“选题依据”的正文中引用，文献列表会按 GB/T 7714-2015 格式自动排在该节末尾：

```bibtex
@article{zhang2024,
  author  = {张三 and 李四},
  title   = {论文题目},
  journal = {软件学报},
  year    = {2024},
  volume  = {35},
  number  = {3},
  pages   = {100--120},
}
```

| 写法 | 效果 | 用途 |
|---|---|---|
| `\cite{zhang2024}` | 上标 [1] | 一般引用 |
| `\cite{a,b,c}` | 上标 [1-3] | 同时引用多篇，连续编号自动合并 |
| `\parencite{zhang2024}` | 平排 [1] | 作为句子成分，如“见文献 [1]” |

- 编号按正文中首次引用的顺序生成；只有被引用过的条目才会出现在列表中。
- 多位作者用 ` and ` 连接，作者超过三位时自动显示为“等”或“et al.”。

### 关键词

中文主题词之间请用 `\quad` 分隔，例如 `异常检测\quad 智能运维`。直接输入的空格在汉字之间会被忽略。英文关键词按表格要求用 `/` 分隔。

### 签名

在 `content.tex` 末尾修改已有字段。图片和日期均可留空，模板会保留手写位置。

```latex
\newcommand{\studentsignature}{signatures/student.png}
\newcommand{\studenttrim}{5 2 5 2}
\newcommand{\supervisorsignature}{}
\newcommand{\supervisortrim}{}
\newcommand{\practicesignature}{signatures/practice.png}
\newcommand{\practicetrim}{}
\newcommand{\signdate}{\signdateformat{2026}{11}{1}}
```

- 图片按原比例缩放，最高 9mm，居中放在横线上。裁剪量按左、下、右、上填写，默认单位为 bp。无需裁剪时留空。日期也兼容直接填写的文字。
- 如果填写的图片路径不存在，编译日志会提示缺失文件，PDF 中只保留横线。请检查最终签名页。
- 本地签名请放在 Git 已忽略的 `signatures/` 目录。其他目录中的图片和已经跟踪的文件仍可能被提交。使用在线平台时，只将图片上传到自己的项目。
- 导师签名图片请由导师本人提供或经导师同意后使用。是否接受签名图片请以学院要求为准；不使用图片时，也可导出 PDF 后打印手签再扫描。

### 特殊字符

以下字符在 LaTeX 中有特殊含义，出现在正文中时需要写成右侧形式：

| 字符 | 写法 | 字符 | 写法 |
|---|---|---|---|
| `%` | `\%` | `&` | `\&` |
| `#` | `\#` | `_` | `\_` |
| `$` | `\$` | `~` | `\textasciitilde` |

`\url{...}` 中的 `%` 和 `#` 同样需要写成 `\%`、`\#`。

## 模板自动处理的排版

以下行为由 `main.tex` 自动完成，了解即可：

- **字体**：优先使用系统或平台已安装的 Times New Roman、宋体、黑体、楷体、华文行楷；没有安装时到 `fonts/` 中查找对应文件（仓库只提供华文行楷，其余需自行放入，见“本地编译”）。勾选框优先使用 DejaVu Sans 的 ☐ / ☑，没有该字体时用绘制的方框代替，两种方式大小一致。
- **封面题目**：一行放得下时居中于第一条横线；放不下时续写到第二条横线；两行仍放不下时自动缩小题目字号（最小 14pt）。
- **固定格子**：简况表的中英文题目、摘要、关键词、选题来源，以及封面信息栏，内容放不下时自动缩小字号（表格最小 7pt，封面信息栏最小 12pt）。
- **正文分页**：各节标题前检查当前页剩余空间，不足时换页，标题不会单独留在页底；正文较长时下一节直接接排，不会留下大片空白。空白模板保持原表“二三 / 四五 / 六七”各占一页的版式。
- **边框**：`原表` 模式下，空白时按原表大小留出填写空间；内容超出时边框随文字跨页，段落可以拆到两页；跨页时各页边框下沿落在同一位置；下一节标题被移到下一页时，上一节边框也延伸到这一位置。页面底部有脚注时，边框会为脚注让出空间。同一页上边框到下一节标题的距离保持一致。
- **签名区**：跟在第七节之后，当前页放不下时整块移到下一页。

## 编译日志中的提示

| 提示 | 含义与处理 |
|---|---|
| `Frame heights changed. Rerun to get cross-references right` | 边框高度在本次编译中有更新，需要再编译一遍。在线平台通常会自动重新编译；若发现边框没有延伸到页底，再点一次 **重新编译** 即可。这不是错误。 |
| `摘要内容较多，字号已自动缩小为 ××，建议精简摘要` | 简况表摘要超过默认 `10pt` 字号容量，已自动缩小字号以完整放入格子，可按需精简。 |
| `××内容过多，缩小字号后仍放不下格子，请精简` | 该固定格子缩到最小字号仍放不下，请精简对应内容。 |
| `封面“××”内容过长，缩小字号后仍放不下，请精简` | 封面信息栏内容过长，请缩短。 |
| `封面题目在 14pt 下仍超过两行，请缩短题目` | 封面题目过长，请缩短。 |
| `无法识别的勾选项“××”，可选项为：……` | 勾选项名称与可选项不一致，请按提示改正。 |
| `无法识别的边框模式“××”，可选项为：原表、紧凑` | `\boxlayout` 填写有误，已按原表排版，请改正。 |
| `The file 'main.bcf' does not contain any citations` | 正文中还没有引用文献，属于正常提示，可以忽略。 |
| `Style 'gb7714-2015' not found` | 编译环境缺少国标参考文献样式。本地编译的安装方法见“本地编译”；在线平台无法自行安装，请按“反馈问题”提供编译日志。 |
| `File 'xstring.sty' not found` | 缺少国标样式依赖的宏包，处理方法同上。 |

## 使用限制

- 单张比一页还高的图、或比边框还宽的表格不会自动缩放，请通过 `width=0.8\linewidth` 等参数自行控制尺寸。
- 插图（`figure`）和短表格（`table`）不能拆分到两页；短表格或固定位置的插图移到下一页时，前一页可能留白。较长的表格可用 `reporttable` 或 `longtable` 自动分页续表。

## 本地编译

使用包含 XeLaTeX 的 TeX 发行版，在项目目录运行：

```sh
latexmk main.tex
```

项目中的 `.latexmkrc` 已指定使用 XeLaTeX（没有这个文件时请运行 `latexmk -xelatex main.tex`）。`latexmk` 会自动编译并运行 Biber 生成参考文献，直到结果稳定为止。若直接使用 `xelatex main.tex`，请按 `xelatex main`、`biber main`、`xelatex main`、`xelatex main` 的顺序编译（插入图片后可能需要再编译一遍），直到日志中不再出现 `Rerun` 提示。

参考文献需要 Biber 和 `biblatex-gb7714-2015` 样式。TinyTeX 等精简发行版可能未预装，可用 `tlmgr` 补装：

```sh
tlmgr install biber biblatex biblatex-gb7714-2015 xstring
```

如果安装后仍提示找不到样式，请运行 `mktexlsr` 更新 TeX 文件索引。

仓库的 `fonts/` 只提供华文行楷。本地缺少 Times New Roman、宋体、黑体或楷体时，需要先安装这些字体，或把对应文件放入 `fonts/`，否则编译会失败。文件名须与 `main.tex` 一致：`times.ttf`、`timesbd.ttf`、`timesi.ttf`、`timesbi.ttf`、`Simsun.ttc`、`SimHei.ttf`、`Kaiti.ttf`。如需在本地显示 DejaVu Sans 的勾选框，可自行安装 DejaVu Sans 字体。

## 修改模板后的测试

修改 `main.tex` 后，可在项目目录运行：

```sh
sh tests/run.sh
```

脚本会编译当前的 `content.tex`，再编译压力文档的干净版和标注版。压力文档包含图表、公式、列表、脚注、长网址及虚构文献。脚本检查模板警告、页底溢出、跨页表格和延后插图的顺序，并比较两版页数和关键位置。结果在 `tests/build/<用例>/main.pdf`。需要 `latexmk` 和 Python 3。

本机和 `fonts/` 中都没有宋体、黑体、楷体、Times New Roman 时，脚本会用仓库中 [Fandol](tests/fandol/) 的宋体、黑体和楷体，以及 TeX Live 提供的 TeX Gyre Termes 进行测试。替代字体只用于回归测试，版面与正式字体会有出入。推送到 GitHub 后，`.github/workflows/build.yml` 会用这种方式自动运行同一脚本。

测试用的三个 OTF 文件取自 [CTAN 的 Fandol 归档](https://ctan.org/pkg/fandol)，保留了原始字体文件、[作者说明](tests/fandol/README)和[许可证](tests/fandol/COPYING)。

## 反馈问题

如遇到问题，请提供编译环境、具体操作、错误日志以及必要的截图或最小复现示例。
