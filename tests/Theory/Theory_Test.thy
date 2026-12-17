(*The theory level: records of every kind, and what record keeps of them outside the theory export,
  written to Theory_Test.IDENTIFIER.out.  The file and the export of a run on the stock tree and
  of one on the private tree must be the same (compare_theory_test.sh)*)
theory Theory_Test
  imports Main
begin

record r0 = a0 :: nat  b0 :: bool
record ('a, 'b :: order) r1 = a1 :: 'a  b1 :: "'b list"
record 'a r2 = "('a, nat) r1" + c2 :: 'a
record r3 = s3 :: nat ("SEL3 _" [1000] 999)

declare [[record_codegen = false]]
record r4 = a4 :: nat
declare [[record_codegen = true]]

record (overloaded) r5 = a5 :: nat
declare [[typedef_overloaded]]
record r6 = a6 :: nat
declare [[typedef_overloaded = false]]

setup \<open>
  Record.add_record {overloaded = false} ([("'a", \<^sort>\<open>type\<close>)], \<^binding>\<open>m\<close>) NONE
    [(\<^binding>\<open>ma\<close>, \<^typ>\<open>'a\<close>, NoSyn)]
\<close>

text \<open>a constant with an alias that ends like an update\<close>
definition g :: "(nat \<Rightarrow> nat) \<Rightarrow> r0 \<Rightarrow> r0" where "g f s = s"
alias y_update = g

text \<open>two records with a field of the same name\<close>
record p = x :: nat
record q = x :: nat

lemma "a0 \<lparr>a0 = 1, b0 = True\<rparr> = 1" by simp
lemma "SEL3 \<lparr>s3 = 2\<rparr> = 2" by simp
value "c2 \<lparr>a1 = (1 :: nat), b1 = [2 :: nat], c2 = 3\<rparr>"

ML \<open>
local
  val ctxt = \<^context>;
  val thy = \<^theory>;
  val lines = Unsynchronized.ref ([]: string list);
  fun say s = lines := s :: ! lines;
  fun content s = XML.content_of (YXML.parse_body s);
  fun guard f =
    (case Exn.result f () of
      Exn.Res s => s
    | Exn.Exn exn =>
        if Exn.is_interrupt exn then Exn.reraise exn
        else
          let
            val msg = Protocol_Message.clean_output (Runtime.exn_message exn);
            (*without the place in the ML source, which the two trees have at different lines*)
            val msg' =
              if String.isPrefix "exception " msg then
                (case first_field "): " msg of SOME (_, rest) => rest | NONE => msg)
              else msg;
          in "error: " ^ msg' end);
  val long = Config.put Name_Space.names_long true ctxt;
  fun term ctxt' t = content (Syntax.string_of_term ctxt' t);
  fun thm_line th = "  " ^ term long (Thm.prop_of th);
  fun rule_line th =
    thm_line th ^ "  cases " ^
      commas (map (#1 o #1) (#1 (Rule_Cases.get th)));

  fun record (short, full) =
    let
      val T = Syntax.read_typ ctxt short;
      val _ = say ("== " ^ full);
      val _ = say (guard (fn () => content (Pretty.string_of (Record.pretty_record long T))));
      val info = Record.the_info thy full;
      val _ = say ("args " ^ commas (map (fn (a, S) => a ^ " :: " ^ commas S) (#args info)));
      val _ = say ("fields " ^ commas (map (fn (c, T) => c ^ " :: " ^ content (Syntax.string_of_typ long T)) (#fields info)));
      val _ = say ("extension " ^ #1 (#extension info));
      val _ =
        List.app (fn (name, ths) => (say name; List.app (say o thm_line) ths))
          [("select_convs", #select_convs info), ("update_convs", #update_convs info),
           ("select_defs", #select_defs info), ("update_defs", #update_defs info),
           ("fold_congs", #fold_congs info), ("unfold_congs", #unfold_congs info),
           ("splits", #splits info), ("defs", #defs info), ("simps", #simps info),
           ("iffs", #iffs info),
           ("surjective", [#surjective info]), ("equality", [#equality info]),
           ("ext_induct", [#ext_induct info]), ("ext_inject", [#ext_inject info]),
           ("ext_surjective", [#ext_surjective info]), ("ext_split", [#ext_split info]),
           ("ext_def", [#ext_def info])];
      fun induct name =
        say ("induct " ^ name ^ guard (fn () =>
          (case Induct.lookup_inductT ctxt name of
            SOME th => rule_line th
          | NONE => " none")));
      fun cases name =
        say ("cases " ^ name ^ guard (fn () =>
          (case Induct.lookup_casesT ctxt name of
            SOME th => rule_line th
          | NONE => " none")));
      val _ = List.app (fn n => (induct n; cases n)) [full, full ^ "_scheme"];
      val consts =
        map #1 (#fields info) @
        map (fn c => full ^ "." ^ c) ["make", "fields", "extend", "truncate"];
      val _ =
        consts |> List.app (fn c =>
          say ("code " ^ c ^ ": " ^ guard (fn () =>
            cat_lines (map (content o Pretty.string_of)
              (Code.pretty_cert thy (Code.get_cert ctxt [] c))))));
      val tyco = #1 (#extension info);
      val _ =
        say ("code constructor " ^ tyco ^ ": " ^ Bool.toString (Code.is_constr thy tyco));
      val _ = say ("typedef info " ^ string_of_int (length (Typedef.get_info ctxt tyco)));
      val _ =
        say ("ctr_sugar " ^
          (case Ctr_Sugar.ctr_sugar_of ctxt tyco of
            SOME {ctrs, ...} => commas (map (term long) ctrs)
          | NONE => "none"));
    in () end;

  fun printed s =
    let val t = Syntax.read_term ctxt s
    in say ("  " ^ s ^ "  =>  " ^ term ctxt t ^ "  |  " ^ term long t) end;
  fun printed_typ config s =
    let
      val T = Syntax.read_typ ctxt s;
      val ctxt' = Config.put Record.type_abbr config ctxt;
    in
      say ("  " ^ s ^ (if config then "" else " (no abbreviation)") ^ "  =>  " ^
        content (Syntax.string_of_typ ctxt' T) ^ "  |  " ^
        content (Syntax.string_of_typ (Config.put Name_Space.names_long true ctxt') T))
    end;
in

val _ =
  List.app record
    [("r0", "Theory_Test.r0"), ("('a, 'b) r1", "Theory_Test.r1"), ("'a r2", "Theory_Test.r2"),
     ("r3", "Theory_Test.r3"), ("r4", "Theory_Test.r4"), ("r5", "Theory_Test.r5"),
     ("r6", "Theory_Test.r6"), ("'a m", "Theory_Test.m"), ("p", "Theory_Test.p"),
     ("q", "Theory_Test.q")];

val _ = say "== printed";
val _ =
  List.app printed
    ["\<lparr>a0 = 1, b0 = True\<rparr>", "r\<lparr>a0 := 1, b0 := False\<rparr>", "a0 r",
     "\<lparr>a1 = (1 :: nat), b1 = [2 :: nat]\<rparr>", "\<lparr>a1 = (1 :: nat), b1 = [2 :: nat], c2 = 3\<rparr>",
     "\<lparr>a1 = (1 :: nat), b1 = [2 :: nat], \<dots> = m\<rparr>", "SEL3 r", "\<lparr>s3 = 1\<rparr>",
     "\<lparr>ma = True\<rparr>", "a0_update (\<lambda>_. 1) (g (\<lambda>_. 2) r)", "\<lparr>p.x = 1\<rparr>", "\<lparr>q.x = 1\<rparr>", "r\<lparr>p.x := 1\<rparr>",
     "r\<lparr>q.x := 1\<rparr>", "p.x r", "q.x r", "r0.make 1 True", "r0.extend r m"];
val _ =
  List.app (fn s => (printed_typ true s; printed_typ false s))
    ["r0", "'z r0_scheme", "(nat, int) r1", "nat r2", "p", "q", "\<lparr>a0 :: nat, b0 :: bool\<rparr>",
     "\<lparr>p.x :: nat\<rparr>", "\<lparr>q.x :: nat\<rparr>"];

val _ =
  File.write
    (Path.append (Resources.master_directory thy)
      (Path.basic ("Theory_Test." ^ getenv "ISABELLE_IDENTIFIER" ^ ".out")))
    (cat_lines (rev (! lines)) ^ "\n");

end
\<close>

end
