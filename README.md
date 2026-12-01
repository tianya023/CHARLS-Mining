# CHARLS-Mining

用 Codex 分析中国健康与养老追踪调查（CHARLS）。给出研究问题和本地数据目录，技能可以检索变量、核对问卷、构建跨波次样本，并生成可复跑的 R 代码。原始调查数据需自行取得。

## 安装与调用

首次安装时，在终端运行以下命令。若已在默认位置通过 Git 安装旧版，见下方迁移说明。

```sh
git clone https://github.com/tianya023/CHARLS-Mining.git ~/.codex/skills/charls-mining
```

在 Codex 中打开能够访问数据的项目，新建聊天，输入 `$charls-mining`，接着写明**数据目录、研究问题、希望得到的结果**。可以先查变量，再决定是否建模。运行随附脚本需安装 R 和 haven，在 R 控制台运行 `install.packages("haven")` 即可安装 haven 及依赖。

如果旧版是克隆到默认目录的 Git 仓库，且新目录尚不存在，可执行以下命令更新。手动安装的副本可以直接用新版目录替换，先保留自己的改动。

```sh
mv ~/.codex/skills/charls-whiter ~/.codex/skills/charls-mining
git -C ~/.codex/skills/charls-mining remote set-url origin https://github.com/tianya023/CHARLS-Mining.git
git -C ~/.codex/skills/charls-mining pull --ff-only
```

## 三个可直接使用的提问

将尖括号里的路径替换为本机资料目录。

**例一 · 查一个变量。** 适合刚拿到数据，想知道题目在哪个文件、怎么编码。

> 用 $charls-mining 在「〈第六轮数据目录〉」查“我感到情绪低落”。按访年列出模块、变量名、题号、值标签和有效人数。把拒答、不知道和题值缺失分别统计。

**例二 · 判断纵向选题能否开展。** 在投入建模前，先看跨波次测量能否衔接、能留下多少样本。

> 用 $charls-mining 读取「〈历年数据和问卷目录〉」，评估能否研究 2015 年睡眠时长与 2018 年抑郁症状的关联。核对两波问卷，说明睡眠时长单位及抑郁量表计分规则，按个人 ID 匹配后给出逐步样本流、有效人数和可重跑的 R 脚本。

**例三 · 参考文献构建队列。** 适合核对论文中某一步筛选或测量处理对结果的影响。

> 用 $charls-mining 读取「〈2011、2015 年数据及文献目录〉」，参照 An 等关于生活满意度、抑郁症状与血压的论文重建队列。列出基线排除条件、个人 ID 的跨波转换和两次血压的测量规则。逐步报告筛选人数，解释与论文最终 4,055 人的差异。

## 直接运行脚本并核对结果

从终端运行，将 `CHARLS_W6_ROOT` 改成包含 `CHARLS-W6-2021`、`CHARLS-W6-2022`、`CHARLS-W6-2023` 三个已解压目录的父目录。

```sh
cd ~/.codex/skills/charls-mining
CHARLS_W6_ROOT="/path/to/CHARLS2021–2023"
Rscript --vanilla scripts/find_variables.R "$CHARLS_W6_ROOT" '^dc053$'
Rscript --vanilla scripts/w6_item_example.R "$CHARLS_W6_ROOT"
```

第一条 R 命令按变量名精确查找，输出 CSV；也可将表达式换成 `depress|hopeful` 检索英文标签。以第六轮发布版 20261110 为例，在 41 个 Stata 文件中查到 3 个匹配项，分别是三个年度认知与抑郁模块中的 `dc053`。

第二条 R 命令回答“第六轮横截面合资格者中，有多少人在登记访年回答了情绪低落这一题？”脚本将个人 ID 和访年一起用于匹配，以下为该版本的实跑结果。

| 样本流 | 人数 |
| --- | ---: |
| 横截面合资格者 | 16,377 |
| 登记访年未匹配到认知与抑郁模块 | 157 |
| 匹配到模块，题值缺失 | 1,185 |
| 回答“不知道”或拒答 | 220 + 63 |
| 有效回答 | 14,752 |

在 14,752 名有效回答者中，1,499 人选择最高频率档（过去一周有 5–7 天），未加权占比为 10.16%。这一比例描述该单题在有效回答者中的分布。估计总体比例需另行处理抽样设计，构建抑郁症状总分则需核对整套条目和计分规则。

有关数据版本、样本权重和文献设计，见[资料与波次](references/local-sources.md)及[研究论文索引](references/studies.md)。
