(*record in the blocks of a concept and in the contexts of its instances.  Every failed check
  fails the build; what is printed is also written to Concept_Test.IDENTIFIER.out*)
theory Concept_Test
  imports Concept.Concept
begin

ML \<open>
fun check name b = if b then () else error ("Concept_Test: failed: " ^ name);
val lines = Unsynchronized.ref ([]: string list);
fun say s = lines := s :: ! lines;
fun content s = XML.content_of (YXML.parse_body s);
fun shown ctxt t = content (Syntax.string_of_term ctxt t);
fun shownT ctxt T = content (Syntax.string_of_typ ctxt T);
fun same ctxt s s' = Syntax.read_term ctxt s aconv Syntax.read_term ctxt s';
fun same_typ ctxt s s' = Syntax.read_typ ctxt s = Syntax.read_typ ctxt s';
(*the term printed as expected, and the printed text read back to the same term*)
fun prints label ctxt s expected =
  let
    val t = Syntax.read_term ctxt s;
    val p = shown ctxt t;
    val _ = say (label ^ ": " ^ s ^ "  =>  " ^ p);
  in
    check (label ^ ": " ^ s ^ " prints as " ^ expected ^ ", not " ^ p) (p = expected);
    check (label ^ ": " ^ p ^ " reads back") (Syntax.read_term ctxt p aconv t)
  end;
fun prints_typ label ctxt s expected =
  let
    val T = Syntax.read_typ ctxt s;
    val p = shownT ctxt T;
    val _ = say (label ^ ": " ^ s ^ "  =>  " ^ p);
  in
    check (label ^ ": " ^ s ^ " prints as " ^ expected ^ ", not " ^ p) (p = expected);
    check (label ^ ": " ^ p ^ " reads back") (Syntax.read_typ ctxt p = T)
  end;
fun read_error ctxt s =
  (Syntax.read_term ctxt s; "no error") handle ERROR msg => Protocol_Message.clean_output msg;
fun typedef_and_ctr_sugar label ctxt tyco =
  (check (label ^ ": typedef info of " ^ tyco) (length (Typedef.get_info ctxt tyco) = 1);
   check (label ^ ": Ctr_Sugar of " ^ tyco) (is_some (Ctr_Sugar.ctr_sugar_of ctxt tyco)));
(*the text that record_cmd fails with in lthy, as the command runs it*)
fun record_error lthy (params, name, parent, fields) =
  (Local_Theory.global_form
    (Record.add_record_cmd {overloaded = false}
      (map (rpair NONE) params, Binding.name name) parent
      (map (fn (x, T) => (Binding.name x, T, NoSyn)) fields)) lthy;
   "no error")
  handle ERROR msg => Protocol_Message.clean_output msg;
fun refused label lthy spec expected =
  let val msg = record_error lthy spec in
    say (label ^ ":\n" ^ msg);
    check (label ^ ": the text\n" ^ msg) (msg = expected)
  end;
\<close>

concept 'a mon = carrier :: "'a set" + mult :: "'a \<Rightarrow> 'a \<Rightarrow> 'a"
  + assumes closed: "x \<in> carrier \<Longrightarrow> y \<in> carrier \<Longrightarrow> mult x y \<in> carrier"
concept 'a mon2 = "'a mon" + e :: 'a


section \<open>A record in a block, used in the rest of the block\<close>

context mon begin

record p = x :: nat  y :: nat

lemma "x \<lparr>x = 1, y = 2\<rparr> = 1" by simp
lemma "y (r\<lparr>x := 3\<rparr>) = y r" by (simp add: p.simps)
lemma fixes r :: p shows "x r = x r"
proof (cases r)
  case (fields a b)
  then show ?thesis by simp
qed
lemma fixes r :: p shows "y r = y r"
proof (induct r)
  case (fields a b)
  then show ?case by simp
qed
fun f where "f \<lparr>x = a, y = b\<rparr> = a"
fun f' where "f' \<lparr>mon.x = a, mon.y = b\<rparr> = b"
lemma "f \<lparr>x = 1, y = 2\<rparr> = 1" "f' \<lparr>x = 1, y = 2\<rparr> = 2" by simp_all

text \<open>a fixed variable of the name of a field\<close>
lemma fixes x :: nat shows "y \<lparr>x = x, y = 2\<rparr> = 2" by simp

ML \<open>
val ctxt = \<^context>;
val _ = check "p.simps" (length (Proof_Context.get_fact ctxt (Facts.named "p.simps")) = 6);
val _ = check "the type p" (same_typ ctxt "p" "mon.p");
val _ = typedef_and_ctr_sugar "block" ctxt "Concept_Test.mon.p.p_ext";
val _ = check "x r" (same ctxt "x r" "Concept_Test.mon.p.x r");
val _ = prints "block" ctxt "x r" "x r";
val _ = prints "block" ctxt "\<lparr>x = 1, y = 2\<rparr>" "\<lparr>x = 1, y = 2\<rparr>";
val _ = prints "block" ctxt "r\<lparr>x := 1\<rparr>" "r\<lparr>x := 1\<rparr>";
val _ = prints "block" ctxt "\<lparr>x = 1, y = 2, \<dots> = m\<rparr>" "\<lparr>x = 1, y = 2, \<dots> = m\<rparr>";
val _ = check "long and bare names: value"
  (same ctxt "\<lparr>x = 1, y = 2\<rparr>" "\<lparr>mon.x = 1, mon.y = 2\<rparr>");
val _ = check "long and bare names: update" (same ctxt "r\<lparr>x := 1\<rparr>" "r\<lparr>mon.x := 1\<rparr>");
val _ = check "long and bare names: more"
  (same ctxt "\<lparr>x = 1, y = 2, \<dots> = m\<rparr>" "\<lparr>mon.x = 1, mon.p.y = 2, \<dots> = m\<rparr>");
val _ = check "long and bare names: field type"
  (same_typ ctxt "\<lparr>x :: nat, y :: nat\<rparr>" "\<lparr>mon.x :: nat, mon.y :: nat\<rparr>");
val _ = prints_typ "block" ctxt "\<lparr>x :: nat, y :: nat\<rparr>" "p";
val _ = check "the other constants by their long names"
  (List.all (fn c => can (Syntax.read_term ctxt) c)
    ["mon.x_update", "mon.p.more", "mon.p.make", "mon.p.fields", "mon.p.extend", "mon.p.truncate"]);
\<close>

record p2 = p + z :: nat
ML \<open>
val ctxt = \<^context>;
val _ = prints "child" ctxt "\<lparr>x = 1, y = 2, z = 3\<rparr>" "\<lparr>x = 1, y = 2, z = 3\<rparr>";
val _ = prints "child" ctxt "r\<lparr>z := 1, x := 2\<rparr>" "r\<lparr>z := 1, x := 2\<rparr>";
\<close>

end


section \<open>The block opened again, a descendant's block, the theory level\<close>

context mon begin
ML \<open>
val ctxt = \<^context>;
val _ = typedef_and_ctr_sugar "reopened" ctxt "Concept_Test.mon.p.p_ext";
val _ = check "reopened: the type p" (same_typ ctxt "p" "mon.p");
val _ = prints "reopened" ctxt "x r" "x r";
val _ = prints "reopened" ctxt "\<lparr>x = 1, y = 2\<rparr>" "\<lparr>x = 1, y = 2\<rparr>";
val _ = prints "reopened" ctxt "r\<lparr>x := 1\<rparr>" "r\<lparr>x := 1\<rparr>";
\<close>
lemma "x \<lparr>x = 1, y = 2\<rparr> = 1" by simp
end

context mon2 begin
ML \<open>
val ctxt = \<^context>;
val _ = check "descendant: the type p" (same_typ ctxt "p" "mon.p");
val _ = prints "descendant" ctxt "x r" "x r";
val _ = prints "descendant" ctxt "\<lparr>x = 1, y = 2\<rparr>" "\<lparr>x = 1, y = 2\<rparr>";
\<close>
end

ML \<open>
val ctxt = \<^context>;
val _ = typedef_and_ctr_sugar "theory" ctxt "Concept_Test.mon.p.p_ext";
val _ = check "theory: x is free" (case Syntax.read_term ctxt "x" of Free _ => true | _ => false);
val _ = prints "theory" ctxt "mon.x r" "mon.x r";
val _ = prints "theory" ctxt "\<lparr>mon.x = 1, mon.y = 2\<rparr>" "\<lparr>mon.x = 1, y = 2\<rparr>";
val _ = prints "theory" ctxt "r\<lparr>mon.x := 1\<rparr>" "r\<lparr>mon.x := 1\<rparr>";
val _ = prints "theory" ctxt "\<lparr>mon.x = 1, mon.y = 2, mon.z = 3\<rparr>" "\<lparr>mon.x = 1, y = 2, mon.z = 3\<rparr>";
val _ = prints_typ "theory" ctxt "mon.p" "mon.p";
val _ = prints_typ "theory" ctxt "'z mon.p_scheme" "'z mon.p_scheme";
val _ = check "theory: a mark reads the bare name"
  (Term.exists_Const (fn (c, _) => c = "Concept_Test.mon.p.x")
    (Syntax.read_prop ctxt "mon (G :: nat mon) \<lbrakk>structure\<rbrakk> \<Longrightarrow> x r = 1"));
\<close>
lemma "mon.x \<lparr>mon.x = 1, mon.y = 2\<rparr> = 1" by simp
value "mon.x \<lparr>mon.x = 1, mon.y = 2\<rparr>"
export_code mon.p.make in SML

text \<open>under the mark of a structure of the context\<close>
notepad
begin
  fix G :: "nat mon" (structure)
  ML_val \<open>
    val ctxt = \<^context>;
    val _ = prints "mark" ctxt "x r" "x r";
    val _ = prints "mark" ctxt "\<lparr>x = 1, y = 2\<rparr>" "\<lparr>x = 1, y = 2\<rparr>";
    val _ = prints "mark" ctxt "\<lparr>mon.x = 1, mon.y = 2\<rparr>" "\<lparr>x = 1, y = 2\<rparr>";
    val _ = prints "mark" ctxt "r\<lparr>x := 1\<rparr>" "r\<lparr>x := 1\<rparr>";
    val _ = prints "mark" ctxt "\<lparr>x = 1, y = 2, z = 3\<rparr>" "\<lparr>x = 1, y = 2, z = 3\<rparr>";
    val _ = check "mark: field type"
      (same_typ ctxt "\<lparr>x :: nat, y :: nat\<rparr>" "\<lparr>mon.x :: nat, mon.y :: nat\<rparr>");
  \<close>
end

record tp3 = "mon.p" + w3 :: nat
ML \<open>val _ = prints "theory child" \<^context> "\<lparr>mon.x = 1, mon.y = 2, w3 = 3\<rparr>" "\<lparr>mon.x = 1, y = 2, w3 = 3\<rparr>"\<close>


section \<open>Refusals\<close>

context mon begin
definition dbl :: "nat \<Rightarrow> nat" where "dbl n = n + n"
local_setup \<open>fn lthy =>
  (refused "a component's name" lthy ([], "cr", NONE, [("carrier", "nat")])
    "The constant name \"carrier\" is already bound to the constant Concept_Test.mon.carrier\n\
    \Failed to define record \"cr\"";
   refused "a definition's name" lthy ([], "cd", NONE, [("dbl", "nat")])
    "The name \"dbl\" is already bound to \"Concept_Test.mon.dbl\" in concept \"mon\"\n\
    \Please use a different name\n\
    \Failed to define record \"cd\"";
   refused "a field of another record" lthy ([], "q", NONE, [("x", "bool")])
    "The name \"x\" is already bound to \"mon.p.x\" in concept \"mon\"\n\
    \Please use a different name\n\
    \Failed to define record \"q\"";
   lthy)\<close>
record q = qx :: bool
ML \<open>val _ = prints "two records" \<^context> "\<lparr>qx = True\<rparr>" "\<lparr>qx = True\<rparr>"\<close>
end


section \<open>A field with mixfix\<close>

context mon begin
record pm = sm :: nat ("SM _" [1000] 999)
ML \<open>val _ = prints "mixfix" \<^context> "SM r" "SM r"\<close>
end
record (in mon) pm2 = sm2 :: nat ("SM2 _" [1000] 999)
ML \<open>
val ctxt = \<^context>;
val _ = check "mixfix under a mark"
  (Term.exists_Const (fn (c, _) => c = "Concept_Test.mon.pm.sm")
    (Syntax.read_prop ctxt "mon (G :: nat mon) \<lbrakk>structure\<rbrakk> \<Longrightarrow> SM r = 1"));
fun outside s =
  "Notation \"" ^ s ^ "\" cannot be resolved: no implicit structure here provides it\n\
  \Please write \"" ^ s ^ "\<^bsub>the structure\<^esub>\" to say which structure is meant";
val _ = say ("mixfix outside: " ^ read_error ctxt "SM r");
val _ = check "mixfix outside" (read_error ctxt "SM r" = outside "SM");
val _ = say ("mixfix outside, by record (in mon): " ^ read_error ctxt "SM2 r");
val _ = check "mixfix outside, by record (in mon)" (read_error ctxt "SM2 r" = outside "SM2");
\<close>
context mon begin
ML \<open>val _ = prints "mixfix, by record (in mon)" \<^context> "SM2 r" "SM2 r"\<close>
end


section \<open>record (in C), instance contexts, zeta\<close>

record (in mon) pin = xin :: nat
context mon begin
ML \<open>
val ctxt = \<^context>;
val _ = typedef_and_ctr_sugar "in" ctxt "Concept_Test.mon.pin.pin_ext";
val _ = prints "in" ctxt "\<lparr>xin = 1\<rparr>" "\<lparr>xin = 1\<rparr>";
val _ = prints "in" ctxt "r\<lparr>xin := 1\<rparr>" "r\<lparr>xin := 1\<rparr>";
\<close>
lemma "xin \<lparr>xin = 1\<rparr> = 1" by simp
end

concept_instance zi: mon where carrier = "UNIV :: int set" mult = "(+)" by -

context zi begin
record pz = xz :: nat
lemma "xz \<lparr>xz = 1\<rparr> = 1" by simp
fun g where "g \<lparr>xz = a\<rparr> = a"
ML \<open>
val ctxt = \<^context>;
val _ = typedef_and_ctr_sugar "instance" ctxt "Concept_Test.zi.pz.pz_ext";
val _ = prints "instance" ctxt "xz r" "xz r";
val _ = prints "instance" ctxt "\<lparr>xz = 1\<rparr>" "\<lparr>xz = 1\<rparr>";
val _ = prints "instance" ctxt "r\<lparr>xz := 1\<rparr>" "r\<lparr>xz := 1\<rparr>";
val _ = prints "instance" ctxt "x r" "x r";
val _ = prints_typ "instance" ctxt "pz" "pz";
val _ = prints_typ "instance" ctxt "'b pz_scheme" "'b pz_scheme";
\<close>
local_setup \<open>fn lthy =>
  (refused "a field of the concept's record, in an instance context" lthy ([], "qz", NONE, [("x", "nat")])
    "The name \"x\" is already bound to \"mon.x\" in concept \"mon\"\n\
    \The instance context \"zi\" cannot bind it to another term\n\
    \Please use a different name\n\
    \Failed to define record \"qz\"";
   lthy)\<close>
end

record (in zi) pz2 = xz2 :: nat
context zi begin
ML \<open>val _ = prints "in instance" \<^context> "\<lparr>xz2 = 1\<rparr>" "\<lparr>xz2 = 1\<rparr>"\<close>
end
ML \<open>val _ = prints "instance, theory" \<^context> "\<lparr>zi.xz = 1\<rparr>" "\<lparr>zi.xz = 1\<rparr>"\<close>

text \<open>a type parameter of a concept named as record's own extension variable: the extension
  variable of a record avoids it (plan 3.1), also where a parameter of the record shadows it\<close>
concept 'z zc = zcar :: "'z set"
context zc begin
record pzz0 = zn :: nat
lemma "zn \<lparr>zn = 1\<rparr> = 1" by simp
record 'z pzz = zf :: 'z
lemma "zf \<lparr>zf = (1 :: nat)\<rparr> = 1" by simp
ML \<open>
val ctxt = \<^context>;
val _ = prints_typ "zeta" ctxt "'b pzz0_scheme" "'b pzz0_scheme";
val _ = check "zeta: the record's own parameter"
  (same_typ ctxt "(nat, unit) pzz_scheme" "nat pzz");
\<close>
end
ML \<open>
val ctxt = \<^context>;
val _ = prints_typ "zeta, theory" ctxt "int zc.pzz0_scheme" "int zc.pzz0_scheme";
val _ = prints_typ "zeta, theory" ctxt "(nat, int) zc.pzz_scheme" "(nat, int) zc.pzz_scheme";
\<close>


section \<open>Block-fixed type variables (plan 3.3)\<close>

record 'c p0 = p0v :: 'c

text \<open>a block-fixed type variable that is not declared is refused, as at theory level\<close>
context mon begin
local_setup \<open>fn lthy =>
  (refused "undeclared, in a field" lthy ([], "act0", NONE, [("act0_f", "'a \<Rightarrow> nat")])
    "Extra free type variable(s) 'a\n\
    \Failed to define record \"act0\"";
   refused "undeclared, only in the parent" lthy ([], "d0", SOME "'a p0", [("k0", "nat")])
    "Extra free type variable(s) 'a\n\
    \Failed to define record \"d0\"";
   lthy)\<close>
end

text \<open>a declared parameter of the name of a block-fixed type variable is a new one
  (type_parameter_shadowing)\<close>
context mon begin
record 'a act = act_f :: "'a \<Rightarrow> 'a"
record ('c, 'd) bx = bxf :: "'c \<Rightarrow> 'd"
record 'a act2 = "'a act" + act_g :: 'a
record 'a d = "'a p0" + k :: nat
ML \<open>
val ctxt = \<^context>;
val _ = check "shadowing: the short name"
  (Proof_Context.read_typ_abbrev ctxt "nat act" = Type ("Concept_Test.mon.act", [\<^typ>\<open>nat\<close>]));
val _ = check "shadowing: the scheme" (same_typ ctxt "(nat, unit) act_scheme" "nat act");
val _ = check "no shadowing: the short name"
  (Proof_Context.read_typ_abbrev ctxt "(nat, bool) bx" =
    Type ("Concept_Test.mon.bx", [\<^typ>\<open>nat\<close>, \<^typ>\<open>bool\<close>]));
val _ = check "no shadowing: the scheme" (same_typ ctxt "(nat, bool, unit) bx_scheme" "(nat, bool) bx");
val _ = check "shadowing: the child"
  (Proof_Context.read_typ_abbrev ctxt "nat act2" = Type ("Concept_Test.mon.act2", [\<^typ>\<open>nat\<close>]));
val _ = check "shadowing: a parent record of theory level"
  (Proof_Context.read_typ_abbrev ctxt "nat d" = Type ("Concept_Test.mon.d", [\<^typ>\<open>nat\<close>]));
val _ = check "shadowing: the block's 'a is still the carrier's"
  (fastype_of (Syntax.read_term ctxt "carrier") = Type (\<^type_name>\<open>set\<close>, [TFree ("'a", \<^sort>\<open>type\<close>)]));
val _ = prints "shadowing" ctxt "\<lparr>act_f = h, act_g = c\<rparr>" "\<lparr>act_f = h, act_g = c\<rparr>";
\<close>
lemma "act_f \<lparr>act_f = Suc\<rparr> = Suc" by simp
lemma "act_g \<lparr>act_f = h, act_g = (1 :: nat)\<rparr> = 1" by simp
end

text \<open>a block opened again reads a record's short type name through concept's qualifiers\<close>
context mon begin
record 'a act3 = "'a act" + act_h :: 'a
ML \<open>
val _ = check "shadowing: the parent in the block opened again"
  (Proof_Context.read_typ_abbrev \<^context> "nat act3" = Type ("Concept_Test.mon.act3", [\<^typ>\<open>nat\<close>]));
\<close>
end

ML \<open>
val ctxt = \<^context>;
val _ = check "shadowing, theory" (same_typ ctxt "(nat, unit) mon.act_scheme" "nat mon.act");
val _ = prints_typ "shadowing, theory" ctxt "nat mon.act" "nat mon.act";
\<close>

text \<open>two parameters of the block, both shadowed\<close>
concept ('aa, 'b) two = car1 :: "'aa set" + car2 :: "'b set"
context two begin
record ('aa, 'b) tw = twf :: "'aa \<Rightarrow> 'b"
ML \<open>
val _ = check "shadowing: two parameters"
  (Proof_Context.read_typ_abbrev \<^context> "(nat, bool) tw" =
    Type ("Concept_Test.two.tw", [\<^typ>\<open>nat\<close>, \<^typ>\<open>bool\<close>]));
\<close>
end

text \<open>a parameter that shadows a block-fixed type variable of sort order is a new one and does
  not take that sort\<close>
concept ('a::order) oc = ocar :: "'a set"
context oc begin
record 'a os = osf :: 'a
record ('a::linorder) os2 = osf2 :: 'a
ML \<open>
fun record_sorts name = map #2 (#args (Record.the_info \<^theory> name));
val _ = check "shadowing: no sort from the block" (record_sorts "Concept_Test.oc.os" = [\<^sort>\<open>type\<close>]);
val _ = check "shadowing: the sort of the header"
  (record_sorts "Concept_Test.oc.os2" = [\<^sort>\<open>linorder\<close>]);
val _ = check "shadowing: the block's 'a keeps its sort"
  (fastype_of (Syntax.read_term \<^context> "ocar") = Type (\<^type_name>\<open>set\<close>, [TFree ("'a", \<^sort>\<open>order\<close>)]));
\<close>
end

text \<open>the stock check outside a block\<close>
local_setup \<open>fn lthy =>
  (refused "extra free" lthy ([], "ef", NONE, [("eff", "'a")])
    "Extra free type variable(s) 'a\n\
    \Failed to define record \"ef\"";
   lthy)\<close>

text \<open>an undeclared type variable in the context of an instance whose type has one\<close>
concept_instance ps: "'a set mon" where carrier = "UNIV" mult = "(\<union>)" by -
context ps begin
local_setup \<open>fn lthy =>
  (refused "undeclared, in an instance with a type variable" lthy ([], "pa", NONE, [("paf", "'a")])
    "Extra free type variable(s) 'a\n\
    \Failed to define record \"pa\"";
   lthy)\<close>
end


section \<open>A record at theory level with a field of the name of one in the block\<close>

record tq = x :: bool
context mon begin
ML \<open>
val ctxt = \<^context>;
val msg = read_error ctxt "x r";
val _ = say ("bare name of two fields: " ^ msg);
(*how the candidates' types print in a block opened again is concept's business*)
val _ = check "bare name of two fields, untyped: concept's refusal"
  (case split_lines msg of
    [a, b, c, d, e] =>
      a = "Ambiguous name \"x\"" andalso b = "Candidates:" andalso
      String.isPrefix "  mon.x  : " c andalso String.isPrefix "  tq.x   : " d andalso
      e = "Please annotate \"x\" with its type"
  | _ => false);
val _ = check "bare name of two fields, typed"
  (same ctxt "x (r :: p)" "Concept_Test.mon.p.x (r :: mon.p)");
val _ = prints "theory-level field in the block" ctxt "tq.x r" "tq.x r";
val _ = prints "theory-level field in the block" ctxt "\<lparr>tq.x = True\<rparr>" "\<lparr>tq.x = True\<rparr>";
val _ = prints "theory-level field in the block" ctxt "r\<lparr>tq.x := True\<rparr>" "r\<lparr>tq.x := True\<rparr>";
val _ = prints "record syntax, two fields" ctxt "\<lparr>x = 1, y = 2\<rparr>" "\<lparr>x = 1, y = 2\<rparr>";
\<close>
end

notepad
begin
  fix G :: "nat mon" (structure)
  ML_val \<open>
    val ctxt = \<^context>;
    val _ = prints "theory-level field under a mark" ctxt "\<lparr>tq.x = True\<rparr>" "\<lparr>tq.x = True\<rparr>";
    val _ = prints "theory-level field under a mark" ctxt "r\<lparr>tq.x := True\<rparr>" "r\<lparr>tq.x := True\<rparr>";
  \<close>
end


section \<open>A theory importing Concept: record at theory level\<close>

record tm = tms :: nat ("TMS _" [1000] 999)
lemma "TMS \<lparr>tms = 1\<rparr> = 1" by simp
ML \<open>
val ctxt = \<^context>;
val _ = check "theory level: names" (same ctxt "tms r" "Concept_Test.tm.tms r");
val _ = check "theory level: the type" (same_typ ctxt "tm" "Concept_Test.tm");
val _ = check "theory level: tm.simps" (length (Proof_Context.get_fact ctxt (Facts.named "tm.simps")) = 4);
val _ = prints "theory level" ctxt "tms r" "TMS r";
val _ = prints "theory level" ctxt "\<lparr>tms = 1\<rparr>" "\<lparr>tms = 1\<rparr>";
val _ = prints "theory level" ctxt "r\<lparr>tms := 1\<rparr>" "r\<lparr>tms := 1\<rparr>";
\<close>

ML \<open>
val _ =
  File.write
    (Path.append (Resources.master_directory \<^theory>)
      (Path.basic ("Concept_Test." ^ getenv "ISABELLE_IDENTIFIER" ^ ".out")))
    (cat_lines (rev (! lines)) ^ "\n");
\<close>

end
