# localized_record 计划（Isabelle2026，concept）

状态：2026-12-16 起稿。
评审 `wf_a204c539-46e`（三个审稿、一个合并、十个辩护、一个裁判，都是 Opus 5.5 xhigh）裁定达到开工标准、不需要复审；十条意见都归作者改，已按裁定改完。评审明细在 `ai-artifacts/reviews/`，不进 git。
concept 的两个钩子在它的树里（`0d4a2b7`，第 3.7 节），重建的分支逐字搬来，不合并 concept；里程碑 0 的探针已跑（第 7 节第 1 步）。第 3.3 节写法二原有的文案按作者 2026-12-20 的类型设计删去。
第一轮评审之后改过的部分（第 3.2 节按 concept 的答复、第 3.3 节按作者的决定、第 3.7 节、第 6 节）送了一轮聚焦评审 `wf_7d7b599c-f5d`（两个审稿、一个合并、五个辩护、一个裁判）：裁定可以进里程碑 0、不需要复审；五条意见都归作者改，已按裁定改完。
取代 `LOCALIZED_RECORD_PLAN.md`（rev 9，2026-12-16 冻结）；rev 9 里仍用得上的决定在第 8 节逐条列出，正文不再引它的编号。
标记：【读源码】【读设计】是读来的，未实测；【实测】写明谁测、探针在哪；【待作者定】【待定，concept】是未决项。

## 0. 作者的决定

- 2026-12-16 03:07:13 UTC：「light locale 方案被完全放弃了，被 concept 机制替代了 ⏎ 在 concept 机制下，record 这边有任何需要的实质性工作吗？local type abbrev 已经实现了」。
- 2026-12-16 03:12:11 UTC：「我的意思是我们不需要再考虑 locale 等了」；03:12:27 UTC 插话：「locale 上 record 的行为我们不用再 hack 了」。
- 2026-12-16 03:14:09 UTC：「确认，写新的短计划 ⏎ 旧的计划直接冻结」。
  确认的是我上一条答复里的两点：范围只有 theory 层与 concept 的块；别的 target 里不加检查、不报错、不测，文档写明不支持。
- 2026-11-23 04:2x UTC（记在 memory `localized-record-wrap-global-form`）：做 localized_record 时，`record` 命令的入口无条件包一层 `Local_Theory.global_form`，只包命令、不包 ML 函数。
- 2026-12-02 12:45:44 UTC（concept 的计划索引转引）：「赞同把这个 feature 并进 concept，local_datatype 和 localized_record 直接排在 concept」。
- 2026-12-16 08:01:01 UTC：「都确认，换基分支，提交计划」：确认第 3.3 节写法二文案的单数版与三个参数的样子；换基分支（第 7 节第 0 步，已做）；提交计划。
- 2026-12-16 08:01:13 UTC：「之后的开工建议 compact 后进行」。
- 2026-12-16 15:10:11 UTC：「批准你进行任意的构建」。
- 2026-12-17 05:54:29 UTC，对代码评审 C2（`definition` 拆两段，还是一次背景步再给类型短名）：「交给 Fable agent 去决策；Fable 认为需要我介入再交给我」。
  Fable agent 定为后者、不需作者介入，条件是两个测试与 `compare_theory_test.sh` 照样过，否则回到拆两段（决定全文在 `ai-artifacts/reviews/2026-12-17-c2-fable-decision.md`，不进 git）。第 3.1、3.3 节照此改写。
- 仍然有效的旧规矩：theory 层的产物与原版逐字节相同（作者 2026-10-12）；旧 ML 接口一个不改（作者 2026-10-12）。
- 2026-12-20，在 TAT record 会话里定的类型设计（原话与时刻取自那个会话的转录）：
  - 06:31:56 UTC：「好的，1. 我建议回滚 2. 取消类型这一侧的 notation table ⏎ 3. 我建议改做另一个 patch 以允许 type_synonym 'a relation = "('a × 'a) set" 以及 `datatype 'a type = ...` 允许重用 the locally fixed type variable 'a， 语义上是 the inner context 覆盖 the outter」。
  - 06:51:42 UTC：「2. 赞同 ⏎ 3. 赞同」，答的是：遮蔽与外层的 sort 无关；作为通用的 Isabelle 扩展，localized_record 复用同一机制。
  - 这取代了下面第 3.3 节原先的写法一（块固定的类型变量作隐含参数）与写法二（同名参数报错）。写法二那句作者 2026-12-16 批过的文案因此删去。
- 2026-12-22 04:23:52 UTC：「发给 notation table，localized_record 由你来做」：localized_record 由 TAT record 会话接手。
- 2026-12-23 09:14:49 UTC：「我建议让 concept feature 依赖 localized_record」。
  09:17:56 UTC：「1. 赞同 (a) ⏎ 2. 下令 ⏎ ⏎ 确认往这个方向做」：
  - (a) 删掉旧分支 `Isabelle2026/localized_record`，同名重建，以 global_form 与 type_parameter_shadowing 为 base；
  - 2 是命令：concept 把 localized_record 加为 base，由 concept D 执行。
- 2026-12-26，B3（template_rules）转告的作者决定：
  - 09:47:06 UTC「赞同 赞成放进 isabelle-base-features」，09:47:28 UTC「赞同叫 hooks ⏎ 第 1 件由你来开」：
    `src/Pure/hooks.ML` 与 `ROOT.ML` 的那一行单独成 feature `hooks`，在 `contrib/isabelle-base-features`，base 是 pristine，由 B3 开；
  - localized_record 与 template_rules 都以它为 base。补丁工具拒绝两个互不相干的 feature 做同一处改动。
  - 作者 2026-12-27 同意把这件事写进本计划（「好」）。

## 现状与下一步（2026-12-27 10:17 UTC 更新）

由 TAT record 会话维护（第 0 节，2026-12-22）。**尚未发布**。作者 2026-12-17：「先不要发布，最后 concept 做好了我们会统一发布」。

- 分支已重建（第 0 节，2026-12-23）：
  - 旧分支停在 `fc88ee8`（合并了 concept `29b8f29`），已从 origin 删掉。备份是 MLML 的 `ai-artifacts/localized_record_old_branch/`：bundle、它自己相对 concept 的差异、两个钩子的差异，不进 git。
  - 旧的两棵树、它们的 git 数据与 heap 已删，按 skill `isabelle-patch-feature` 3.10 第 3 步。
  - `new-tree --base Isabelle2026/global_form --base Isabelle2026/type_parameter_shadowing` 建了新分支，起点是两个 base 的合并 `1edf933`（global_form/3 `beb201d`，type_parameter_shadowing `44c88cc`），已推送到 origin。stock 树在 `1edf933`。
  - feature 仓库里 `.gitmodules` 与两棵树已由 new-tree 暂存，登记提交还没做，等作者下令。
- 私有树里未提交的改动：
  - 旧分支自己的 `record.ML`、`typedef.ML`、`ctr_sugar.ML` 原样打上；
  - concept `0d4a2b7` 的两个钩子与 `caaaad7` 的 `Hooks` 函子（`hooks.ML` 与 `ROOT.ML` 的一行）逐字搬来（第 3.7 节）；第一次构建因缺 `HOOKS` 失败，补上函子后重跑；
  - 第 3.3 节的新做法。
- `tests/Concept/Concept_Test.thy` 已按第 3.3 节改写，未提交。
- theory 层测试与探针已通过（2026-12-23 14:40 UTC，cslh19，作者同意挪过去跑）：
  - 两棵树的副本放在 cslh19 的 `/var/tmp/lr_tat_record_cR`，标识改为 `-cR`；运行脚本是同目录的 `run.sh`。
  - `compare_theory_test.sh -o threads=24` 的结果：写出的文件与 theory 导出都与 stock 相同。
  - 探针 `LR_Shadow_Probe` 构建成功，其中的断言全部成立。探针在 MLML 的 `ai-artifacts/localized_record_rework/probe`，不进 git。
- concept D 已推送类型侧回滚的第 2 步（concept `c3f8f59`，feature 仓库 `eb5d867`）：
  - `typedecl.ML` 与 `term_position.ML` 已回到 base 的文本；
  - 本 feature 搬来的两个钩子没有变；
  - 它等本 feature 的提交号，然后合并（它的第 3 步）。

- 代码评审已做：作者 2026-12-23「启动评审」，与 TAT Record 的改动同一次运行（`wf_b202366f-086`，每个目标三名审查者、合并、逐条辩护、裁判，都是 Opus 5.5 xhigh）。
  - 裁定：产品代码达到全部验收条件，钩子与 `hooks.ML` 与 concept 的原文逐字相同，不需要复审，没有要作者定的。
  - 归我改的，已改：块里的测试在 concept 第 4 步之前用不到重开块里的类型短名（C1），补了带 sort 的 concept 的遮蔽测试（C2），计划里与代码不符的几处（C4）。C3 驳回。
  - 评审明细在 MLML 的 `ai-artifacts/localized_record_rework/review_2026-12-23/`，不进 git。

- 已提交并推送（作者 2026-12-23「全部批准，提交并推送」，含新文件 `src/Pure/hooks.ML`）：私有树 `8253993`，feature 仓库的登记提交 `f0c540c`；提交号已发给 concept D。

- concept D 已把本 feature 合并进 concept 并推送（2026-12-24）：
  - concept 分支的合并提交 `c33cafb`，登记 base 的提交 `33dac25`；feature 仓库 `dd52d77`。
  - 它的回归在合并上通过：Pure、HOL、Concept 与它的 13 个测试 session。
  - `Localized_Record_Concept_Test` 在它的副本上通过，日志在 MLML 的 `ai-artifacts/concept_D_open_items_2026-12-15/type_rollback/full3.log`。

- TAT 的 Record 部分已做完（TAT `8ba6196`、`a51255b`）：插件加载 `TAT_Record.ML`，Record 的 Isabelle 测试在 `c33cafb` 的 concept 树上通过，含块里以裸短名作父；TAT 拆分求值钩子后（`6e2921e`）在 `d1dda4b` 上重跑仍通过。

- concept 第 4 步落地（concept `d1dda4b`）后，块测试在重开的块里改回类型短名，并在重开的块与后代 concept 的块里各查一次 `p` 读作 `mon.p`；在 `d1dda4b` 的副本上通过。

- concept 把"no structure here provides it"改成"no implicit structure here provides it"（concept `819d3ca`，作者 2026-12-24 批）：块测试里引的那句跟着改（`476d1f0`，已推送）。
  这次没有自己构建：逐字对照了 concept 的 `concept_notation.ML`，concept D 在它的副本上跑过并通过。

**下一步**：
1. 把 feature `hooks` 加为第三个 base（第 0 节，2026-12-26）。B3 树里的 `hooks.ML` 与 `ROOT.ML` 那一行与本 feature 的逐字节相同（2026-12-26 用 cmp 查过）。
   等 B3 告知 `hooks` 的提交已在 origin，再按作者的命令做：
   - skill `isabelle-patch-feature` 3.7：`.gitmodules` 的 base 加上 `Isabelle2026/hooks`，提交、推送；
   - 3.3：`new-tree --merge Isabelle2026/hooks`，再 `git merge --no-commit`。两边加的是同一个文件、同一行，不冲突，也不手删；合并后本 feature 的补丁不再带这两处；
   - 构建并比较 theory 层测试（`compare_theory_test.sh`）、构建块测试，提交，`init.sh`，推送；把提交号告诉以本 feature 为 base 的 concept 会话。
   - 本 feature 要等 `hooks` 先发版才能发版（3.3）。
2. 发版等作者下令（2026-12-17：「最后 concept 做好了我们会统一发布」），按 skill `isabelle-patch-feature` 3.4。

- 作者已批准在这两棵树上运行 Isabelle 构建和测试。不做变异检查，重点是代码评审。
- 提交、推送、发布分别等作者下令；新增文件提交前逐个经作者批准。计划只手改，评审明细不进 git。对别的项目的请求要作者同意；别的会话转来的作者决定只算信息。

## 1. 目标与范围

- `record` 成为 local theory 命令。
- theory 层：产物与原版逐字节相同。
- concept 的块（`concept C … begin … end`、`context C begin … end`、`(in C)`）与 instance context（`context C.x begin`、`(in C.x)`）：
  - `record` 可写，在 `global_form` 之下运行，与 `definition`、`datatype` 同列（concept 设计 A 区 7.7）；
  - 定义之后，同一个块的后半段马上能用 record 的类型、常量、规则；
  - 块关了、重开、theory 层，看到的都与在 theory 层定义的 record 相同，只差名字。
- 不支持：stock locale、class、instantiation、overloading、bundle、无名 context、experiment。
  代码里不检查、不报错，不设计、不测；用户文档写明。
  `global_form` 自己对 class 等 target 也是这个做法（`contrib/global_form` 计划 3.7），concept 设计 A 区 7.10 对不支持的用法同样。

## 2. 前提

- base（第 0 节，2026-12-23）：`Isabelle2026/global_form` 与 `Isabelle2026/type_parameter_shadowing`；concept 把 localized_record 加为 base。
  补丁链因此是 `… → global_form → localized_record → concept`，type_parameter_shadowing 经 localized_record 进 concept。
  - global_form 给 `Local_Theory.global_form`、`global_form_result` 与开关 `Local_Theory.global_form_enabled`；concept 的 target 打开块时置为真。
  - type_parameter_shadowing 给 `Typedecl.shadow_type_parameters`（它的计划 `ai-artifacts/TYPE_PARAMETER_SHADOWING_PLAN.md` 第 3.3、4.3 节）。
  - 两个钩子原在 concept 的树里（`0d4a2b7`），现在随本 feature 放在下面（第 3.7 节）。
- 不再用 concept 的 `Typedecl.fixed_names`、`Typedecl.Local_Type_Names`：concept 回滚局部类型缩写时删掉它们（concept D 2026-12-23 告知）。重开的块与子 concept 的块里，类型的短名由 concept 经 default_fact_qualifiers 的名字查找给出，要等 concept 类型回滚的第 4 步；在那之前这些块写长名 `C.p`（第 3.2 节）。
- concept 的块的 background naming 是 theory 的 naming 加上 concept 名这一段 mandatory path（`concept_package.ML` 的 `block_naming`）。
  `definition double` 在 `monoid` 的块里得到 `monoid.double`，就是这个缘故。【读源码】
- concept 的块怎样存东西【读源码，`concept_package.ML` 的 `notes`、`declaration`】：
  - 事实只存进 theory，用 global form；声明性的 attribute 在 theory 施一次、在块的每一层各施一次（`Local_Theory.map_contexts`）；
  - declaration 进 theory，也进块的每一层；
  - 块里的事实短名由 lookup chain 解析到 `T.C.foo`；块的各层不另记本地的名字（设计 A 区 7.4、7.5）。
- `record.ML` 在 concept 的树里与 Isabelle2026 原版相同，2446 行；Isabelle2025-2 到 2026 只改了 8 行。【读源码，git diff】
  下文的行号都是 Isabelle2026 原版的 `src/HOL/Tools/record.ML`。
- 今天 `record` 是 theory 层命令（:2426-2432，`Outer_Syntax.command` 加 `Toplevel.theory`），写不进任何块，`global_form` 也就无处可包。

## 3. 设计

### 3.1 总形状

- 命令用 `Outer_Syntax.local_theory` 注册，保留原版的 parser，与 `datatype` 的写法相同（bnf_lfp.ML:1878-1880）：
  `… >> (fn ((overloaded, x), (y, z)) => Local_Theory.global_form (add_record_cmd {overloaded = overloaded} x y z))`。
  - `(in C)`、`(in C.x)` 由 Pure 的 `Parse.opt_target` 读；`Parse.target` 读到 `( in` 才确定（parse.ML:433），所以 `record (overloaded) …` 等原版接受的输入照旧。【读源码】
  - `private record`、`qualified record` 在支持的范围里报 Pure 的 `Missing local scope`：concept 的块不开 scope（name_space.ML:451-454）。不写文档、不测。【读源码】
- `record` 的逻辑内容全部用原版代码在 background theory 里建：
  1. 背景步：原版 `definition`（:1841）整个，一次 `Local_Theory.background_theory_result`。只改三处：多一个参数（lthy 已用的名字，给 `zeta` 用）、`zeta` 那一行、返回值（字段 selector、带 attribute 的六条事实）。
     两条类型缩写照原版在里面用 `Typedecl.abbrev_global` 建，带全部参数，位置与次序照原版。
  2. 类型短名：对 `p`、`p_scheme` 各一次 `Local_Theory.type_alias`，与 `Typedecl` 给它声明的类型起短名相同（第 3.2 节）。
  3. 常量短名：钩子 A 在背景步之前问；有应答时字段以 `NoSyn` 进背景步，之后带原来的 mixfix 登记（第 3.2 节）。
  4. 刷新打开的 context：一次 `Local_Theory.map_contexts`，把第 3.4 节列的东西放进当时打开的每一层。
- 背景步经 `Local_Theory.background_theory_result`，名字因此用 target 的 background naming：
  theory 层是 theory 的 naming；concept 的块里是 `T.C`，record 叫 `T.C.p`，常量 `T.C.p.x`，事实 `T.C.p.simps`。
- 为什么是这个形状：
  - theory 层逐字节相同：theory 的每一处改动都出自原版 `definition`，次序照原版。
    第 2 步在 theory 层给两个类型名再加一次 alias，原版的 `abbrev_global` 已经加过：`Name_Space.alias` 对已有的同一条不改什么（name_space.ML:545-554、library.ML:842-847、table.ML:560-565），concept 的 alias 监听在块外也不做事。
    这一条靠这个论证与 `compare_theory_test.sh` 的实测，不再是按构造；第 4 步只改 lthy 的各层 context，不改 theory。
  - 只有一条路径：theory 层与块走同一段代码，不按 target 分支；类型短名与常量短名、attribute、typedef 与 Ctr_Sugar 一样，都是背景步之后补进 lthy。ML 的 `Record.add_record` 也走这条路径（第 3.6 节）。
  - 原版 `definition` 一字不动（除上面三处），以后的 Isabelle 改动合并时不撞上大段缩进变动；先前拆成两段的做法让后半段约 240 行整体缩进，Isabelle2025-2 到 2026 的改动里就有一处落在这段里（Fable agent 核）。
  - concept 自己存块的事实就是"只存进 theory，attribute 在每一层施一次"，第 4 步做的是同一件事；块里的事实短名由 lookup chain 给出，不用别名。
  - 为什么不在块的 lthy 里建逻辑内容：rev 9 列的理由（出自 rev 3 的评审，读源码得来）在 Isabelle2026 里仍然适用：`Goal.prove_sorry lthy` 不让自由变量变 schematic；`Typedef.add_typedef lthy` 把类型变量声明进 context，之后 `Typedecl.abbrev` 报 `Locally fixed type arguments`。
- `global_form` 对背景步不起作用：背景步的证明在 theory 的 context 里做，本来就没有块的假设。
  第 2、3 步的登记与第 4 步的刷新也不涉及假设。照作者的规矩仍然包上，与别的入口一致。
- 内部的扩展类型变量 `zeta`（:1881 附近）改为避开 lthy 里已用的名字：`Name.variants`，以 `Variable.names_of lthy` 与 `alphas` 为已用。
  否则块固定了 `'z` 时，登记进块里的 selector 带着 `zeta = 'z`，块里读它时这个 `'z` 被读成块固定的 `'z`：`zn ⦇zn = 1⦈` 类型错（Fable agent 的探针）。测试在 zeta 一节有这一条。
  theory 层 `Variable.names_of` 为空，值与原版相同。
- 检查与读入改在 lthy 的 context 上：字段类型可以用块里的类型短名；重名检查用 `Local_Theory.full_name lthy binding`。theory 层与原版相同。

### 3.2 块里的名字

- 事实：`p.simps`、`p.cases` 等由 lookup chain 解析到 `T.C.p.simps`（设计 A 区 7.4）。【读设计；探针 (a) 实测】
- 类型：第 3.1 节第 2 步的 `type_alias` 给声明它的块短名 `p`、`p_scheme`；重开的块与子 concept 的块里由 concept 的名字查找给出（concept D 2026-12-23 告知，两者相容）。
  - 这项查找是 concept 类型回滚的第 4 步（default_fact_qualifiers 的类型名查找，concept `d1dda4b`）。
- 常量的全名与名字空间：
  - 全名是 `T.C.p.x`，`C` 是 mandatory、`p` 不是；名字空间里能读的写法是 `C.x`、`C.p.x`、`T.C.p.x`，打印成 `C.x`。【读源码；裁判按 name_space.ML 算出；探针 (a) 实测】
- 裸的短名：只有字段的 selector（`x`、`y`）有，与块里的 `definition` 一样经 concept 登记（concept D 定，第 3.7 节）。
  - 其余常量在块里也写长名：`C.x_update`、`C.p.more`、`C.p.more_update`、`C.p.make`、`C.p.fields`、`C.p.extend`、`C.p.truncate`、`C.p_ext`。
  - 理由（concept D）：这些固定的名字在同一个块的两个 record 之间会撞；更新常量与 `p_ext` 带着 record 的打印翻译，concept 在打印翻译之前就会换掉登记过的常量，`r⦇x := 1⦈` 会印成 `x_update (λ_. 1) r`。
  - 登记：背景步之前在 lthy 上问 Pure 的钩子 A（第 3.7 节）。有应答时，字段 selector 用 `NoSyn` 声明，类型短名给了之后对每个字段调一次应答的函数，给 `((binding, mixfix), Const (selector, 它的类型))`，binding 与 mixfix 取写的；对 `more` 等不调。没有应答时照原版。
- 按字段名写的 record 语法（`⦇x = 1, y = 2⦈`、`r⦇x := 1⦈`、`⦇x :: nat, y :: nat⦈`）：
  - record.ML 自己的 translation 经常量的名字空间解析字段名：读入用 `Proof_Context.intern_const`（:644、:694），更新写成常量 `x_update` 交给常量解析（:716），打印用 `extern_const`（:773、:865、:897）。【读源码】
  - concept 的常量短名经 `Syntax_Phases.Decode_Free` 换掉，`Decode_Free` 只看 `Free`，到不了上面的 translation；所以 record 语法这一侧由本 feature 改。【读源码】
  - 一个辅助函数 `block_field ctxt name`：Pure 的钩子 B 给出的 `short_name_consts ctxt name` 里第一个是字段的那个，没有时 `NONE`。读和印都只在它给出字段时与原版不同；其余分支一字照原版。
  - 读法 `intern_field ctxt name`：`block_field` 给出的字段，否则原版 `Proof_Context.intern_const ctxt name`。用在 :644、:694 与 `split_args`。
  - :716：`block_field ctxt name = SOME c` 时写出带标记的常量 `c ^ "_update"`，否则照原版写不带标记的 `suffix updateN name`；`record_update_tr` 因此要带 context。
  - 印法 `extern_field ctxt c`：`block_field ctxt (Long_Name.base_name c) = SOME c` 时印基本名，否则原版 `extern_const ctxt c`。用在 :773、:865。
  - :897：取字段 `unsuffix updateN d`；`block_field` 对它的基本名有回答时（这里有这个裸名的字段）印 `extern_field ctxt` 给的字段名，否则照原版 `try (unsuffix updateN) (Proof_Context.extern_const ctxt d)`。
    这样更新形式与值、类型两种形式用同一条规则。只在 `block_field` 给出的正是它时才印基本名不够：theory 层另有同名字段的 record 时，它的更新常量 `tq.x_update` 被 `extern_const` 印成 `x_update`，块里读回成块里的字段（代码评审 C1，已补测试）。
  - 为什么不让印法以 `intern_field` 读回为准：钩子 B 为空时那就是 `intern_const` 读回，绕过了 `Name_Space.extern_if` 的 `names_unique`、`names_long` 与 `printable_const` 的否决（name_space.ML:306-335）。
    例：`record p = x :: nat` 之后 `record q = x :: nat`，原版把 q 的值印成 `⦇q.x = 1⦈`，那样会印成 `⦇x = 1⦈`。（聚焦评审 C2）
    concept D 决定的字面写法是"`intern_field` 读得回时印裸名"；这里收窄到钩子 B 的那一支，保留它第 3 节"theory 层按构造不变"的意思，不需要 concept 再答。
  - 裸名按上下文带的结构读，同一项里写的 mark 不算；几个候选时取第一个，不报（原版 record 语法按最新的声明取，同样不报）。长名写法处处照旧有效。
  - `split_args`（:621-628）：原版要求每个写出的名字是全名的字符串后缀。改为先认 `intern_field ctxt name = field`，再做原样保留的后缀测试；两个调用处传 `ctxt`。
    这取代 rev 9 已批的那条（作者 2026-10-12，先认 `intern_const`）：`intern_field` 在没有结构时就是 `intern_const`。
    不加这条，块里的 record 打印成 `⦇C.x = 1, y = 2⦈` 就读不回去，块关了之后的 theory 层也一样。原版接受的输入照旧；原版拒绝的，有的变为接受（例如 theory 层 `⦇T.x = 1⦈`）。
- 字段的 mixfix：钩子 A 有应答时，selector 用 `NoSyn` 声明，mixfix 随登记交给 concept，与块里的 definition、datatype 的构造子相同；没有应答时照原版交给 `Sign.declare_const_global`（:2063-2064）。
- theory 层：钩子 A 无应答，声明与 mixfix 照原版；钩子 B 在没有结构时为空，印法照原版，读法只差 `split_args` 多认的那一条，原版接受的输入读法照旧。import 了 `Concept` 的 theory 也如此。
- 钩子在写代码之前就到了（第 7 节第 2 步），所以没有"钩子到之前"的过渡期。
- 探针 (a)、(a′) 的实测与本节的预计一致，细节在第 7 节第 1 步：
  - 名字空间的写法与打印；
  - 不加 `split_args` 那一条，打印出的 `⦇C.x = 1, y = 2⦈` 读不回；
  - 登记之后 `x` 作项可读，record 语法仍不认 `x`；
  - 钩子 B 对 `x` 给出 selector。

### 3.3 块固定的类型变量

concept 的块固定了 `\<S> :: 'a C`，所以 `'a` 在块里是块固定的类型变量（contextually fixed type variable）。例子都在 `group` 的块里，`'a` 是它的载体类型。

现行规则（作者 2026-12-20，第 0 节），与 `type_synonym`、`datatype` 在 type_parameter_shadowing 下相同：

写法一，没有声明为参数的块固定类型变量，拒绝，报原版的错：

```
record 'b act = f :: "'a ⇒ 'b ⇒ 'b"
```

- `add_record` 的检查照原版：字段类型与父参数里没有声明的类型变量（`subtract (op =) params spec_frees`）报 `Extra free type variable(s) 'a`，带第二行 `Failed to define record "act"`。不加新文案。
- `'a` 只出现在父参数里也一样（`record d = "'a p0" + k :: nat`）。

写法二，声明的参数与块固定的类型变量同名，接受；这个参数是新的类型变量，不继承块里 `'a` 的 sort：

```
record 'a q = g :: 'a
```

- `add_record_cmd` 读之前调 `Typedecl.shadow_type_parameters lthy params (父类型与各字段类型的文本)`，与 `abbrev_cmd`、`co_datatype_cmd` 相同（type_parameter_shadowing 计划第 4.3 节）：
  - 声明的参数用换名函数换成内部名，在读入用的上下文上声明 sort 约束；
  - 父类型用 `read_typ_abbrev`、字段用 `read_typs`，都在装了映射的读入上下文上读，次序与原版相同，前一步的 sort 带给后一步；
  - 换名后的规格交给原 lthy 上的 `local_add_record`。没有要换的名字时两个函数都是恒等，读法与原版相同。
- theory 里是 `'b_ group.q` 这样的类型，参数名是内部名，只差名字；块外写 `nat group.q`。
- ML 的 `local_add_record` 收的是已经构造好的类型，照原有约定不换名：调用方不传块里已固定的参数（与 `BNF_FP_Def_Sugar.co_datatypes` 一样；ML 的调用方可信，不加检查）。

对照：原版 `datatype` 在块里写法一报 `Extra type variables on right-hand side: "'a"`【探针 (d) 实测】；装了 type_parameter_shadowing 后写法二接受（它的测试）。

以下是 2026-12-20 之前的写法一、写法二，已被取代，留作来历：

作者的话：
- 2026-12-16 04:12:53 UTC，问写法一：「这个定义是对的对吗？就是我们想支持的 local type abbrev 机制对吗？」；我答是：块里的短名正是一条局部类型缩写。
- 04:13:53 UTC：「我只是认为 `record 'a q = g :: 'a` 这个可以是错的，我们可以要求不允许覆盖 contextually fixed type variables」。
- 04:26:57 UTC：「确认，写法一接受；第 3.7 节交给 concept ⏎ 写法二的报错里错误是什么你说清楚了吗？"Locally fixed type arguments "'a" in type declaration "q"" 就这一句读者知道这是错误吗？？」

旧写法一，没有声明为参数的块固定类型变量，接受：

```
record 'b act = f :: "'a ⇒ 'b ⇒ 'b"
```

- 规则：多出来的参数是原版 `subtract (op =) params spec_frees`（字段类型与父参数里没有声明的类型变量，:2341）中 `Typedecl.fixed_names lthy` 报出的那些；`err_extra_frees` 只报其余的。theory 层 `fixed_names` 为空，这就是原版。
  - 所以 `'a` 只出现在父参数里也算（例如父是写法一的 record，或 `record d = "'a p0" + k :: nat`）。
- theory 里建一个真的类型 `('b, 'a) group.act`：块的 `'a` 成为 record 多出来的类型参数。
  - 次序：声明的参数按写的次序，然后多出来的参数按 `TFrees.keys` 的次序（`fast_string_ord`，与 `Generic_Target.define` 给多出来的类型参数排的次序相同），`_scheme` 里最后是 `zeta`。保留块里的名字与 sort（作者 2026-10-17、10-18 定的规则，rev 9）。
  - 块外写全全部参数，例如 `(nat, int) group.act`、`(nat, int, unit) group.act_scheme`。
- 块里的短名 `'b act` 是一条局部类型缩写，意思是 `('b, 'a) group.act`，`'a` 取块的那个。
  - 它走 concept 已支持的机制：concept 的测试在 `monoid` 的块里写 `type_synonym ('b, 'c) r = "'a × 'b ⇒ 'c"`，块里 `(nat, bool) r` 读作 `'a × nat ⇒ bool`（`contrib/concept/tests/Type_Notation/Type_Notation_Test.thy:57`）。
- 做法：
  - 背景步里建 record 时，参数是声明的参数加多出来的参数；原版 :2058-2061 的两条全局缩写 `group.act`、`group.act_scheme` 也留在背景步里、带全部参数建。theory target 的 background naming 没有多出的路径，名字是 `T.group.act`。【读源码】
  - 然后是第 3.1 节第 2 步，所有 record 同一条路，与 `give_short_name` 的做法相同：`Typedecl.Local_Type_Names.invoke (Context.Proof lthy) (lthy, map #1 extras) NONE`，没有多出来的参数时 extras 为空。
    - 得到 `SOME register` 时调两次：record `(binding, declared, NoSyn, Type (全局名, args))`；scheme `(scheme 的 binding, declared @ [zeta], NoSyn, Type (scheme 的全局名, args @ [TFree (zeta, [])]))`。
    - `args` 是声明的参数取空 sort，再接多出来的参数保留它们的 sort。concept 的 `global_type` 只在参数的 sort 都为空时把意思当作 theory 里的类型的短名（concealed 的检查与 def markup 看它，concept_type_notation.ML:52-54、83-96）；多出来的参数是块自己的类型变量，照原样给（Fable agent 核）。
      这一点批量测试测不出，靠读代码。
    - 得到 `NONE` 时照 `give_short_name`，对两个名字 `Local_Theory.type_alias`：instance context（concept 对空的 extras 不应答）与 theory 层走这里。
  - 为什么不在 lthy 上调 `Typedecl.abbrev`：它用 `cert_typ_syntax` 证书化右边，`normalize = true`，缩写全部展开（typedecl.ML:176，type.ML:239、:290-292）。
    concept 照原样存右边，读的时候只代换，所以块里的短名会意思成展开后的 `('b, 'a, unit) group.act_ext`，以它作父时原版 `read_parent` 报 `Unknown parent record`；
    父参数只用作 phantom 参数时展开后不含 `'a`，`Typedecl.abbrev` 会走 `basic_decl` 把全局名再声明一次。直接问钩子，意思就是以 record 名为头的类型，两件都不发生。【读源码；聚焦评审 C1】
  - 同全名不冲突：concept 的 `register` 里 `global_type` 给 `NONE`，条目是局部缩写；`register_type_key` 只拒绝 concept 自己的类型名或已经绑过的 key（concept_type_notation.ML:76-99，concept_type_notation_table.ML:299-314）。【读源码】
- 这与 `definition` 在 `global_form` 下的做法一致：用到的固定类型变量成为全局常量的参数（`global_form` 计划第 1 节）。
- 不加新文案。
- 例外：在类型带类型变量的 instance context 里，短名会碰上 concept 现有的报错 `It is not supported yet to declare the type "act", which depends on …, in the context of a concept instance`（concept_type_notation.ML:108-115）。这是 concept 统一的规则，不是新文案。
- 里程碑 1 里它是单独的一步，排在其余做完之后。

旧写法二，声明的参数与块固定的类型变量同名，报错：

```
record 'a q = g :: 'a
```

- Pure 自己的那句（在 lthy 上调 `Typedecl.abbrev` 时 `global_type` 报的 `Locally fixed type arguments "'a" in type declaration "q"`）不用：作者 04:26:57 指出它只说事实，读的人不知道错在哪、该怎么改；rev 9 那句 `Locally fixed type argument "'a" in record specification` 同样。
- 改为 `add_record` 自己的检查，与原版的其余检查放在一起（:2338-2359 的 `errs`），在建任何东西之前报：对每个声明的参数 `(a, S)`，`Typedecl.fixed_names lthy (TFree (a, S))` 非空即报。theory 层这个集合为空，检查恒过。
- 文案：作者 2026-12-16 07:11:12 UTC「批准复数版文案」。拟稿经过：我的第一稿作者说"还是太糊"，他给了一版，我改了四处（包装行放最后、去掉重复的 record 名、补主语、"Please" 开头不带句号），他批了。
  - 复数版，已批：
    ```
    The type parameters "'a" and "'b" are fixed in this context
    Please use other names if you mean type variables other than the fixed ones
    Failed to define record "q"
    ```
  - 单数版，作者 08:01:01 UTC 确认：
    ```
    The type parameter "'a" is fixed in this context
    Please use another name if you mean a type variable other than the fixed one
    Failed to define record "q"
    ```
  - 第三行是原版的包装 `Failed to define record`，不是新文案。
  - 参数名用已有的 `implode_space (Try.serial_commas "and" (map quote names))` 列，与 atp_proof.ML:165 相同（`Try.serial_commas` 在 HOL.thy 里先于 Record.thy 加载）。
    得到 `"'a"`、`"'a" and "'b"`、`"'a", "'b", and "'c"`；三个及以上带 serial comma，与 concept 的 `commas_and` 不同，作者 08:01:01 UTC 确认。（聚焦评审 C5）
- 因为写法二不接受，rev 9 给声明的参数换新鲜名的那一套不需要：多出来的参数从不换名。

### 3.4 块的后半段马上能用

原版直接改 theory。块里已经打开的各层 context 是在 record 之前做出来的，看不到 Generic_Data 里的新条目，要关了块再重开才有。第 3.1 节第 4 步把下面这些放进打开的每一层：

- 六条带 attribute 的事实（`simps`、`iffs`、`induct_scheme`、`induct`、`cases_scheme`、`cases`）上原版的 attribute 列表：`simp`、`iff`、`case_names`、`induct type`、`cases type`；
  对的是背景步登记的同一批定理，不造新名字；concept 的 `notes` 是同一个做法。
- typedef 的 info 与 Ctr_Sugar 的条目：都是 Generic_Data，原版用 `_global` 的登记只写 theory，打开的各层看不到。【读源码】
  用 rev 9 设计过的两个只增导出 `Typedef.transfer_info`、`Ctr_Sugar.transfer_ctr_sugars` 把它们补进打开的各层，按类型名合并。
  读它们的例子：`fun` 经 `Ctr_Sugar.ctr_sugar_of` 查模式（fun.ML:41），不补的话同一个块里以 record 为模式的 `fun` 报 `Non-constructor pattern`。
- 不用补的：
  - `Record.Data` 与 `Iso_Tuple_Thms` 是 Theory_Data，读取经 `Proof_Context.theory_of`，处处立刻可见；代码生成是 theory 的；打印翻译与语法随 `Proof_Context.transfer` 到。【读源码】
  - Spec_Rules：它的 `Spec_Rules.add` 是一个 `Local_Theory.declaration`（spec_rules.ML:160-179），在每种 target 里都会写 theory，与第 4 步"不改 theory"相违；Item_Net 也做不成合并式的导出。
    它的读者（Sledgehammer、Nitpick/Nunchaku、`code_pred`）不在第 1 节的承诺里；块关了再开就有。
    以后若要同一个块里也有，唯一干净的形状是一个只增的、逐层施的 generic add，不是合并。
- 块里 `declare [[typedef_overloaded]]`、`declare [[record_codegen = false]]` 进 theory（设计 A 区 7.5、7.6），背景步里的 typedef 与代码生成因此读得到；rev 9 为此做的"在 lthy 上读、传进背景"不再需要。【探针 (b) 实测】
  块关了之后 theory 里仍是块里设的值：这是 concept 的 `declare` 把 attribute 施在 theory 上的结果，不归本 feature。

### 3.5 父 record

- 原版 `read_parent`（:2298）用 `Proof_Context.read_typ_abbrev` 读父类型，取头常量为 record 名，查不到报 `Unknown parent record`。
- 块里写短名 `p` 作父：第 3.1 节第 2 步的 `type_alias` 把短名指向类型缩写的全名 `T.C.p`，原版读父用的 `read_typ_abbrev`（`Type.mode_abbrev`）不展开它，所以读出的头就是 `T.C.p`，原版认它。【读源码；块里的测试在 concept 的树上验证】
- 预计成立，所以 rev 9 的"父写的是哪个类型，父就是那个类型所代表的 record"（作者 2026-10-17 接受）不做。

### 3.6 ML 接口

- 旧名全部保留，类型与语义不变。
- 新增 `Record.local_add_record : {overloaded: bool} -> (string * sort) list * binding -> (typ list * string) option -> (binding * typ * mixfix) list -> local_theory -> local_theory`；
  旧 `add_record` = `Named_Target.theory_map o local_add_record`，与命令走同一条路径。
- 导出今天私有的 `add_record_cmd : {overloaded: bool} -> (string * string option) list * binding -> string option -> (binding * string * mixfix) list -> local_theory -> local_theory`。
  TAT 以 `Toplevel.local_theory NONE NONE (Record.add_record_cmd …)` 调它；TAT 在 theory 层统一设 `typedef_overloaded`。
  `global_form` 只包命令：TAT 若要在 concept 的块里调，自己包。
- 对 TAT 的承诺（rev 9，2026-10-14）：补丁落地后把最终的名字与签名发给 TAT record 会话。已发（第 7 节第 5 步）；2026-12-23 起 localized_record 本身由 TAT record 会话做，签名不变。

### 3.7 与 concept 的交界

- 已答：块里 record 的常量短名、record 语法、字段 mixfix。
  - 本项目作者 2026-12-16 04:26:57 UTC 同意交给 concept；当日发给 concept A1、D。
  - concept D 当日答，由 concept 的作者委托给 Fable agent 定；决定全文 `ai-artifacts/concept_D_open_items_2026-12-15/fable/block_record.md`（主仓库），任务书在同一目录的 `BRIEF_BLOCK_RECORD.md`。
  - 结论写在第 3.2 节：只有字段 selector 有裸短名；record 语法认裸字段名；块里的字段 mixfix 交给 concept。
  - 接口：concept 在它的 Isabelle 树的 Pure 里加了两个通用的 `Hooks`，不提 concept，进了 `Isabelle2026/concept` 的 `0d4a2b7`（concept D 2026-12-16 告知）。
    2026-12-23 本 feature 改到 concept 下面（第 0 节），两个钩子逐字搬进本 feature，放在与 concept 的树里相对原版代码相同的位置；concept 合并时两边加的是同样的几行，若出现两份由 concept D 留一份（concept D 2026-12-23 同意）。【读源码】
    钩子所用的 `Hooks` 函子（`src/Pure/hooks.ML`，concept `caaaad7` 加的，之后没改过）与 `ROOT.ML` 里加载它的一行也一起逐字搬来：新 base 里没有它，Pure 编不过（2026-12-23 实测）。已告诉 concept D。
    - 钩子 A，声明：`Local_Theory.Local_Const_Names`，`arg = local_theory`，`state = ((binding * mixfix) * term -> local_theory -> local_theory) option`，仿 `Typedecl.Local_Type_Names`；
    - 钩子 B，读：`Proof_Context.Short_Name_Consts` 与 `Proof_Context.short_name_consts : Proof.context -> string -> string list`，没有包按自己的方式读这个名字时为空。
  - concept 的应答在 `contrib/concept`：钩子 B 由 D 区答（`26f6863`）；钩子 A 由 A 区答（`191e2c4`），theory 层与 stock locale 不答，concept 的块里先 `check_constant` 再登记，instance context 里直接登记。【读源码，concept D 告知】
  - concept 那边接受的代价（Fable agent 签收）与给用户文档的一段话归 concept 自己报它的作者，本项目不转述；第 6 节照它的第 6 节列测试。
  - 它待实测的一点与本项目有关：探针 (a) 加"一个块里两个 record"与"字段与 component 同名"；已测，结果在第 7 节第 1 步。
  - 它另记的一点归 concept：concept 的拒绝文案引用早先的常量时用 `extern_const`，新常量在非 mandatory 的限定词下会接管同名常量的访问名，引用可能印成 `??.T.C.x`；块里先 `definition` 再 `datatype` 今天就会遇到。
- 已答：record 的事实不经 concept 的 `notes`，不触发 concept 的钩子 `Noted`，这样是对的。
  concept E 2026-12-16 答：导入只复制 note，note 是第一条前提为某个变量的 concept fact（`C ?S`）的规则；没有 concept 前提的规则从不是 note，它的 attribute 在 theory 里已经处处生效，无可复制（E 区设计 3.3、3.7，第 15 节第 19 项）。
  这由已定的导入设计推出，不需要 concept 的作者新定。localized_record 存的事实都没有 `C ?S` 前提，所以导入不需要它们，也不需要接口。

## 4. 改动的文件

- `src/HOL/Tools/record.ML`：命令改为 `Outer_Syntax.local_theory`；`definition` 只改三处（`zeta` 的已用名字、返回值）；`add_record` 改在 lthy 上，一次背景步之后给类型短名、登记字段；第 3.4 节的刷新；第 3.2 节问钩子 A 登记字段、`block_field` 与读印的四处、`split_args` 多认一条；第 3.3 节 `add_record_cmd` 调 `shadow_type_parameters`；两个新导出。
- `src/Pure/Isar/local_theory.ML`、`src/Pure/Isar/proof_context.ML`：钩子 A、B；`src/Pure/hooks.ML` 与 `src/Pure/ROOT.ML` 的一行：`Hooks` 函子（第 3.7 节）。2026-12-23 起都是本 feature 的改动。
- `src/HOL/Tools/typedef.ML`、`src/HOL/Tools/Ctr_Sugar/ctr_sugar.ML`：各加一个只增的导出（第 3.4 节）。
- `spec_rules.ML` 与任何 `.thy` 不改。

## 5. 用户可见的文案

- 没有新文案。第 3.3 节旧写法二那句已批的文案随 2026-12-20 的决定删去；写法一报原版的 `Extra free type variable(s)`。
- 文案逐字照原版；`add_record` 的检查与各步的错误都带原版的第二行 `Failed to define record "p"`。
- 不支持的 target 不报错，所以没有文案；用户文档里"不支持"的那句话报作者逐字批。
- 本 feature 自己的用户文档写明（文档由我定，CLAUDE.md）：块里的 record 的类型参数照 type_parameter_shadowing 的规则，声明的参数遮蔽块固定的同名类型变量，没有声明的报错。concept 设计 A 区 12.27 的那段归 concept，不动。

## 6. 测试

- 放在 `contrib/localized_record/tests/`，跟代码一起提交；每条检查失败就让构建失败；负例的文案逐字比对。
  - `tests/ROOTS` 列出 `Theory`、`Concept` 两个目录，各有自己的 ROOT，所以只建 theory 那个时不必有 concept。
  - 结果写进 theory 旁的 `NAME.IDENTIFIER.out`，IDENTIFIER 是跑它的树的 `ISABELLE_IDENTIFIER`，两棵树的不互相覆盖；`.gitignore` 的 `/tests/**/*.out` 使它们不进 git。
- session `Localized_Record_Theory_Test`（`tests/Theory`），只 imports `Main`：theory 层逐字节相同。
  - 一组 record 定义（无参数、带参数与 sort、带父、带 mixfix、`record_codegen = false`、`typedef_overloaded`），再加一个用 ML 定义的：
    `setup ‹Record.add_record {overloaded = false} ([("'a", \<^sort>‹type›)], \<^binding>‹m›) NONE [(\<^binding>‹a›, \<^typ>‹'a›, NoSyn)]›`；
  - 把 theory 里新出现的名字、类型与缩写、事实的命题与标签、`print_record`、Induct 表里的条目、代码等式写进文件；
  - 两个有同名字段的 record（`record p = x :: nat`、`record q = x :: nat`）：值、更新、字段形式的类型印出来的样子写进文件，`[[names_long]]` 开与关各一次；
  - 一个常量带以 `_update` 结尾的 alias（`alias y_update = g`），夹在 record 更新里打印，走到 `dest_update` 的原版分支；
  - 在 stock 树与私有树上各跑一次，文件逐字节相同；
  - dump 的做法：concept、global_form 的测试里没有；用 Isabelle 自己的 theory 导出（选项 `export_theory`），它给出新出现的类型与缩写、常量、公理、定理、spec rules、typedef 与 datatype 的条目、事实名，按声明次序；
    导出里没有的（`print_record`、record 数据表里的定理、Induct 表、代码等式、打印出来的样子）由 theory 里的 ML 写进 `.out`；
  - `tests/compare_theory_test.sh` 在两棵树上各建一次、导出 `theory/**`，去掉 serial 号、对它的引用与 command id，再比较导出与 `.out`；
    PIDE 那几份导出时有时无（同一 session 两次构建实见），是展示用的，不比。
  - 【实测，2026-12-23，cslh19】在 `1edf933` 上，stock 与带未提交改动的私有树：`.out` 原样逐字节相同；`theory/**` 去掉 `serial`、`ref`、`id` 后逐字节相同。此前 stock `0caf667` 与私有树 `6194388` 也如此。
- session `Localized_Record_Concept_Test`（`tests/Concept`），parent 是 `Concept`：
  - 块里定义 record 之后、同一个块里：
    - `simp` 用 `p.simps`；`cases r`、`induct r` 对 `r :: p` 用 record 的规则，case 名是 `fields`；`p.simps` 短名可读；类型短名 `p` 可读；
    - `fun f where "f ⦇C.x = a, y = b⦈ = a"` 成功；
    - `ML_val` 断言：扩展类型上 `length (Typedef.get_info @{context} T)` 是 1，`Ctr_Sugar.ctr_sugar_of @{context} T` 是 `SOME`；
  - 块关了之后的 theory 层与重开的块：同上，名字是 `C.p…`；`value`、`export_code` 可用；
  - instance context 里同样一组；
  - `record (in C)` 写在 theory 层、`record (in C.x)`：与块里写的那组观测相同；
  - 打印读回：record 值、更新、字段形式的 record 类型，打印出来的文字读回同一个项或类型；在块里、重开的块里、instance context 里、块关了之后的 theory 层各一次；
  - 子 record 以块里的 record 为父（块里与 theory 层各一次）；
  - `zeta`：一个 concept 的类型参数叫 `'z`（注释一行说明），在它的块里定义 record，theory 里有 `C.p_scheme`，块里 `p_scheme` 可读；record 自己声明 `'z`（遮蔽块的 `'z`）时也一样；
  - 第 3.3 节写法一：没声明的块固定类型变量在字段里、只在父参数里各一次，报原版的 `Extra free type variable(s) 'a`；类型带类型变量的 instance context 里同样；
  - 第 3.3 节写法二：
    - theory 层的类型只有声明的参数；块里 `nat act` 读作 `nat C.act`，`(nat, unit) act_scheme` 与 `nat act` 是同一个类型；
    - 参数是新的类型变量：`act_f ⦇act_f = Suc⦈ = Suc` 在块里可证，块的 `carrier` 仍是 `'a set`；
    - 以写法二的 record 为父的子 record，块里与重开的块里各一次（重开的块里父写短名，第 3.2 节）；父是 theory 层的 record；
    - 两个参数都遮蔽块的类型变量；
    - 参数带 sort `order` 的 concept 的块里：遮蔽的参数是 sort `type`，头里写了约束的参数取自己的 sort，块里的 `'a` 仍是 `order`；
  - 原版的 `Extra free type variable(s)` 在块外照旧：theory 层字段用到没声明的 `'a` 时报原版的错；
  - 照 concept D 决定全文第 6 节（钩子已到，与上面的同时写）：
    - `x r` 在块里、重开的块里、后代 concept 的块里、instance context 里读得到、印成裸名；块外写 `C.x r`；类型短名 `p` 在重开的块与后代 concept 的块里读作 `C.p`；
    - 一个块里两个 record 都成功；`C.x_update`、`C.p.more`、`C.p.make`、`C.p.fields`、`C.p.extend`、`C.p.truncate` 在块里读得到；
    - 裸字段名的 record 语法三种形式（含 `… = m`）读成与长名写法相同的项或类型；子 record 跨两段扩展：`⦇x = 1, y = 2, z = 3⦈`；
    - 打印读回：块里与 context 的 mark 下印裸名；theory 层印 `⦇C.x = 1, y = 2⦈`；块里 `r⦇x := 1⦈` 印成更新，不是 `x_update …`；
    - theory 层另有一个同名字段的 record：类型定得下时（`x (r :: p)`）裸名读作块里的那个；定不下时（`x r`）报 concept 的 `Ambiguous name "x"`，列出两个候选，要求标类型（比对除候选类型一栏外的文字：重开的块里类型怎样印是 concept 的事）；另一个印成 `tq.x` 并读得回。
      concept D 2026-12-16 答：这是设计 D 本来的行为（2.4、5.6 至 5.8），它的决定全文第 3 节那句写得太宽，已在设计 D 第 14 节第 9 条补上这个例子。record 语法里的字段名不在此列（经钩子 B）。
    - 带 mixfix 的字段，在块里与经 `record (in C)` 各一次：块里与 mark 下读得到；块外报 concept 现有的文案；theory 的语法里没有它的产生式；
    - 拒绝，文案逐字比对：字段与 component 同名；与块里的 definition 同名；两个 record 有同名字段；instance context 的那种；
    - 块里固定了变量 `x` 时 `⦇x = 1⦈` 不受影响；
    - import 了 `Concept` 的 theory 里在 theory 层定义的 record：mixfix 进 theory 的语法，名字照原版。
  - 本 feature 在 concept 下面，所以这个 session 只能在含本 feature 的 concept 树上建，不进本 feature 的发版构建（`tools/required_sessions.txt`、`tools/release_build.sh` 只列 theory 层那个）。
  - 2026-12-23 按第 3.3 节的新规则改写，还没跑：要等 concept D 把新的 localized_record 合进 concept。
    改写前（`f1331fe`）在旧的私有树上通过。

复现上述测试（从 MLML 根目录运行）：

- 等机器空闲，从没有 `ISABELLE_*` 变量的 shell 一次跑一项。下面两条命令各自加前缀 `systemd-run --user --scope -q --unit=<名称> nice -n 19 choom -n 1000 --`，超时后确认对应的 scope 已停止。
  - `bash contrib/localized_record/tests/compare_theory_test.sh -o threads=8`
  - concept 合并本 feature 之后，在 concept 的私有树上：`contrib/concept/worktrees/Isabelle2026-concept/bin/isabelle build -o threads=8 -d contrib/Performant_Isabelle_ML -d <contrib/concept 的快照> -d contrib/localized_record/tests Localized_Record_Concept_Test`。
    `contrib/concept` 用 `git archive` 的快照，不直接用其他会话正在改的工作区，以免构建中途出现 `Incoherent digest`。

## 7. 步骤

0. 换基分支，已做（作者 2026-12-16 08:01:01 UTC 下令；skill `isabelle-patch-feature` 3.7、3.3）：
   第 1 步的检查成立（我们的分支只含 pristine，concept 含 pristine）；`.gitmodules` 的 base 改成 `Isabelle2026/concept`，提交 `b187c0d` 并推送；
   `isabelle-patch-control new-tree --merge Isabelle2026/concept` 给出 `6d05d19`，`merge --no-commit` 快进到它；`init.sh` 把 stock 树移到 `6d05d19`；分支推送到 origin。
1. 里程碑 0 探针，在 stock 树上（concept 的树、没有本 feature），要作者下令构建 stock 树的 HOL 与 `Concept`：
   - (a) 在 concept 的块里用 `local_setup` 以 `Local_Theory.background_theory (Record.add_record …)` 模拟原版 record，量块里哪些写法读得到：常量 `x`、`p.x`、`C.x`、`C.p.x`，record 语法 `⦇x = 1⦈`、`⦇C.x = 1⦈`、`r⦇C.x := 1⦈`，事实 `p.simps`；
     另量两种情形（concept D 要求）：一个块里两个 record；字段与 concept 的 component 同名（例如 `monoid` 的块里字段叫 `carrier`），多出的写法 `monoid.carrier` 会不会在 theory 层遮住 concept 自己的 `monoid.carrier`。钩子到了之后这种字段由 concept 拒绝。
   - (b) 块里 `declare [[typedef_overloaded]]`、`declare [[record_codegen = false]]` 之后，theory 层的 record 是否照办。
   - (c) 在 concept 的块里 `type_synonym 'b s = "'b list"`，然后 `ML_val ‹Proof_Context.read_typ_abbrev @{context} "nat s"›`，预计头是 `T.C.s`、不展开；这就是 `read_parent` 的读法。instance context 里同样一次。
   - (c′) 写法一的登记：块里一个 `local_setup` 在背景里用 `Typedecl.abbrev_global` 建 `('b, 'a) s`（`'a` 是块固定的），再照第 3.3 节直接问 `Typedecl.Local_Type_Names` 登记短名 `'b s`；
     然后 `read_typ_abbrev "nat s"` 预计给 `(nat, 'a) T.C.s`、不展开。再做一次 `'a` 只作 phantom 参数的。
   - (d) `Typedecl.fixed_names` 在块里对 `'a` 的回答；`datatype` 在块里对第 3.3 节两种写法的反应，作对照。
   - 另加 (a′)：钩子已到，(a) 再做一次，字段 selector 照第 3.2 节交给钩子 A。
   结果【实测】：我 2026-12-16 09:4x UTC 在 stock 树 `0d4a2b7`、`contrib/concept` `191e2c4` 上，以 `isabelle console -n -l Concept` 逐条执行；
   探针在 `contrib/localized_record/ai-artifacts/probes/m0/`（`body.thy`、`run.ML`、`out.txt`），被 gitignore。theory 名 `T`，concept `mon`、`mo`、`hk`。
   - (a) 块里：
     - `mon.x`、`mon.p.x`、`T.mon.p.x` 读作 `T.mon.p.x`，印成 `mon.x`；`x` 是自由变量，`p.x` 未定义；
     - 类型 `mon.p` 可读，`p` 不可读（这里没有登记短名）；事实 `p.simps`、`mon.p.simps`、`T.mon.p.simps` 都可读。
   - (a) record 语法，块里与 theory 层相同：
     - `⦇mon.p.x = 1, mon.p.y = 2⦈` 可读，`r⦇mon.x := 1⦈` 可读；
     - 值印成 `⦇mon.x = 1, y = 2⦈`，读这串文字却报 `expecting field "T.mon.p.x" but got "mon.x"`：这就是第 3.2 节 `split_args` 那一条要补的。
   - (a) theory 层：`mon.x` 等同块里；`p.simps` 不可读，`mon.p.simps` 可读。
   - (a) 一个块里两个 record，都有字段 `x`，不登记：`mon.x` 读作后一个；值各印成 `⦇mon.p.x = 1, y = 2⦈`、`⦇mon.q.x = True, w = 1⦈`。
   - (a) 字段与 component 同名（`mo` 的块里 record `cr` 的字段 `carrier`），不登记：
     - theory 层 `mo.carrier`，连全名 `T.mo.carrier`，都读作 `T.mo.cr.carrier`；`mo.carrier G` 对 `G :: _ mo` 类型错；
     - 块里裸的 `carrier` 仍是 concept 的 component。
     - 所以这样的字段必须拒绝；钩子 A 的应答里 concept 的 `check_constant` 拒绝它（concept 的测试 `Command_Test` 末节）。
   - (a′) 交给钩子 A 之后，块里：
     - `x`、`hk.x`、`hk.p.x` 读作 `T.hk.p.x`，项印成 `x`；重开的块里同样；theory 层 `x` 是自由变量，`hk.x` 可读；
     - record 语法仍不认：`⦇x = 1, y = 2⦈` 报 `"x" is no proper field`，`r⦇x := 1⦈` 报 `Undefined constant: "x_update"`，值印成 `⦇hk.x = 1, y = 2⦈`；这是第 3.2 节读印四处要改的；
     - `short_name_consts ctxt "x"` 是 `[T.hk.p.x]`，`"p.x"` 是 `[]`。
   - (a′) 同一个块里第二个 record 也有字段 `x`：concept 拒绝，文案
     `The name "x" is already bound to "hk.p.x" in concept "hk"` ⏎ `Please use a different name`；与第 6 节"两个 record 有同名字段"的拒绝相符。
   - (b) 块里 `declare [[record_codegen = false, typedef_overloaded]]`：theory 的两个值随即改了；块里背景建的 record 不做代码生成的设置（扩展类型不是 `equal` 的 instance）；块关了之后 theory 里仍是这两个值。
   - (c) 块里 `type_synonym 'b s = "'b list"`：`read_typ_abbrev "nat s"` 是 `nat T.mon.s`，不展开。instance context `zi`（`int mon`）、`ps`（`'a set mon`）里同样：`T.zi.s1`、`T.ps.s2`。
   - (c′) 背景里 `Typedecl.abbrev_global` 建 `('b, 'a) T.mon.s3`（右边 `'b list × 'a`）、`('b, 'a) T.mon.s4`（右边 `'b list`，`'a` phantom），再直接问 `Local_Type_Names` 登记 `'b s3`、`'b s4`：
     - `read_typ_abbrev "nat s3"` 是 `(nat, 'a) T.mon.s3`，`"nat s4"` 是 `(nat, 'a) T.mon.s4`，不展开；重开的块里同样；`read_typ` 照常展开。
   - (d) `fixed_names` 对 `'a` 给 `['a]`，对 `'b` 给 `[]`，对 `'a ⇒ 'b` 给 `['a]`。`datatype` 两种写法都拒绝（文案在第 3.3 节"对照"）。
   - 都与第 3 节的预计相符，第 3 节的设计不用改。
2. 已做：concept 的两个钩子进了它的树 `0d4a2b7`，concept D 2026-12-16 告知（第 3.7 节）。
   `isabelle-patch-control new-tree --merge Isabelle2026/concept` 给出 `0d4a2b7`，`merge --no-commit` 从 `6d05d19` 快进；`init.sh` 把 stock 树移到 `0d4a2b7`；分支未推送。
3. 私有树里写第 3 节的全部与第 6 节的测试。第一稿已写（2026-12-16），未提交：
   - 代码：`record.ML` 照第 3.1 至 3.6 节；`typedef.ML`、`ctr_sugar.ML` 各一个只增的导出。
     第一稿在两条类型缩写处切开 `definition`（差异约 670 行，多半是缩进）；评审 C2 之后改为一次背景步，差异约 190 行（第 4 步）。
   - 测试：两个 session 都过；theory 层逐字节相同已实测（第 6 节）。
   - 第一次构建只出过一个错：`definition` 新加的参数与它里面已有的局部名 `names` 重名，改名为 `used`。
4. 代码评审 `wf_6f4e253e-34e`（三个审稿、一个合并、六个辩护、一个裁判，Opus 5.5 xhigh），2026-12-16：六条意见。
   - 归我改、改后不需复审的五条，已改：
     - C1：第 3.2 节 `:897` 那一条，见该节；
     - C4：随 C1 改为一个 `case`；
     - C3、C5、C6：补测试，包括 `'z` 的 record 不用 `'z` 的情形、structure mark 下的 record 语法、instance context 的拒绝与类型短名、theory 层的名字照原版。
   - 新检查都先见过失败：C1 的更新形式在改之前失败；C3 在把 `Variable.names_of lthy` 换成 `Name.context` 的变异下报 `Locally fixed type arguments "'z" in type declaration "pzz0_scheme"`。
   - 改成一次背景步（C2）之后又各见一次失败（2026-12-17）：
     - 同一个 zeta 变异下，新加的 `lemma "zn ⦇zn = 1⦈ = 1"` 报类型错，`zn :: 'z zc.pzz0_scheme ⇒ nat`；
     - 去掉类型短名没有应答时的 `type_alias`，instance context 里报 `Undefined type name: "pz"`。
   - 改后两个测试都过，`compare_theory_test.sh` 仍报相同。
   - C2：`definition` 拆成两段（后半段约 240 行缩进变动），还是一次背景步再给类型短名。作者交 Fable agent 定（第 0 节），定为后者；已照改（第 3.1、3.3 节）。
     改前的代码存在 `ai-artifacts/reviews/2026-12-17-optionA*`。评审明细在 `ai-artifacts/reviews/`，不进 git。
   - 作者 2026-12-17：「变异测试不重要的，可以跳过」「重点交给代码评审」。
   - 聚焦复审 `wf_b947ec74-e1e`（三个审稿、一个合并、四个辩护、一个裁判），2026-12-17：四条，裁定改完不需再审。
     - C1：`dest_update` 里 `d` 不以 `_update` 结尾的那一支漏了原版写法；常量有以 `_update` 结尾的 alias 时 theory 层打印与原版不同。已改回原版写法，`Theory_Test` 加一条这样的 alias 与打印。
     - C2：类型短名的意思里参数取空 sort、多出来的参数保留 sort，测试测不出，写进注释。
     - C3：块里有声明参数、没有块固定变量的 record（`record ('c, 'd) bx`）补两条检查。
     - C4 驳回：instance context 里类型短名重开之后读不到，是 concept 的规则，`type_synonym` 同样。
5. 已给 TAT record 会话发最终的签名。
6. 等 concept 完成后再做首次发版的准备（skill `isabelle-patch-feature` 3.4、补丁工具的 RELEASE.md "First-time setup"）：`tools/required_sessions.txt`、`tools/release_build.sh`、README 里给外部用户的那一行；新文件逐个经作者批准。
   发版构建只建 `Localized_Record_Theory_Test`；块里的测试在 concept 那边跑（第 6 节）。
7. 改到 concept 下面（作者 2026-12-23，第 0 节）。已做：
   - 备份旧分支，删旧的两棵树与 origin 上的旧分支；`new-tree` 以 global_form、type_parameter_shadowing 为 base 重建分支（`1edf933`）并推送；
   - 搬来旧分支自己的改动与两个钩子；第 3.3 节改为新规则；改写块里的测试（第 6 节）。
   - theory 层测试与探针已通过（2026-12-23，cslh19）；代码评审 `wf_b202366f-086` 已做，按裁定改了块里的测试与本计划。
   接下来：作者下令后提交、推送（含 feature 仓库的登记提交）；concept D 合并本 feature；在 concept 的树上跑块里的测试。

## 8. rev 9 的决定：沿用与删去

沿用（内容按本计划改写）：
- theory 层逐字节相同、旧 ML 接口不改：第 0 节。
- 逻辑内容在 background theory 里用原版代码建：第 3.1 节；rev 9 的"在类型缩写处拆开"已删，改为一次背景步之后给类型短名（Fable agent 2026-12-17 定，第 0 节）。
- `record` 自己的数据表保持 Theory_Data、一行不改；打印翻译留在背景步里：第 3.4 节。
- ML 接口与对 TAT 的承诺：第 3.6 节。
- `zeta` 避开 lthy 已用的名字：第 3.1 节。
- `split_args` 先认一条按名字空间的读法（作者 2026-10-12 批的是 `intern_const`）：第 3.2 节，现在用 `intern_field`，没有结构时就是 `intern_const`。理由不是别名，而是块里的 record 打印成 `C.x`，不加这条就读不回。
- 块固定的类型变量作多出来的参数（rev 9 叫隐藏参数）与写法二的报错：2026-12-16 沿用过，2026-12-20 由作者的新决定取消（第 0 节、第 3.3 节）。
  现在没有声明的照原版报错；声明的参数与块固定的同名时，由 type_parameter_shadowing 换成新鲜的内部名，与 rev 9 原先"给声明的参数换新鲜名"的意思相同，做法改为共用 `Typedecl.shadow_type_parameters`。
- 定义之后在打开的各层施 attribute（rev 9 里叫"3E 之后一次 `map_contexts`"）：第 3.4 节，现在对所有 target 是同一条路径。
- typedef.ML、ctr_sugar.ML 的两个只增导出：第 3.4 节。
- 父 record 按类型解析：不用，块里写短名作父照原版读（第 3.5 节）。

删去：
- 块里的行为与 `datatype` 一致这条基线，以及各 target 的语义与已知差异（rev 9 第 5.2 至 5.8 节）。
- theory 层与块分两路（`theory_level`）、块里的事实别名与常量别名、`record_qualify`。
  去掉 `theory_level` 也去掉了 rev 9 把字段 mixfix 分两路交的做法；那个做法在 concept 的块里本来也帮不上（第 3.2 节）。
- 块参数与 record 常量同名时的拒绝。
- 在 lthy 上读 `record_codegen`、`typedef_overloaded` 再传进背景（探针 (b) 核）。
- Spec_Rules 在打开的各层的补法（第 3.4 节）。
- light locale 的全部：块里的语义与测试、嵌套 `assumes` 与 K 标签、对 light 的请求、与 light 的时序。
- 借 light 的 golden 工具；五个测试 session 缩成两个。
- 补丁系统迁移之前的工具与 stock 副本。
