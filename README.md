# CHARLS-Whiter

用于中国健康与养老追踪调查（CHARLS）的 Codex 技能。给它一个研究问题和本地数据目录，即可按调查波次检索变量、核对题意和取值，检查模块间匹配，再构建分析样本。研究设计参考了三篇基于 CHARLS 的实证论文。

## 安装

将仓库克隆到 Codex 个人技能目录，在新聊天中输入 `$charls-whiter`。以下命令采用默认技能目录。

```sh
git clone https://github.com/tianya023/CHARLS-Whiter.git ~/.codex/skills/charls-whiter
```

## 使用

> 用 $charls-whiter 检查我的 CHARLS 数据中，哪些波次可以研究睡眠时长与后续抑郁症状。列出文件、题号、测量时间和可匹配人数，再建议分析设计。数据目录是……

两个辅助脚本使用 R 和 haven（含其依赖 tidyselect）。从仓库目录执行，把路径替换为自己已获取并解压的数据位置。

```sh
Rscript --vanilla scripts/find_variables.R "/path/to/CHARLS" 'depress|^dc053$'
Rscript --vanilla scripts/w6_item_example.R "/path/to/W6"
```

第二条命令使用第六轮的三个年度目录及样本信息表，输出单题的未加权频数和各类缺失人数。原始数据、问卷和论文需自行获取。详细的波次结构、访次匹配依据及参考文献见[资料索引](references/local-sources.md)和[研究设计说明](references/studies.md)。
