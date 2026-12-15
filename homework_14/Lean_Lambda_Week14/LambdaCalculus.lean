/-!
# 第 14 週　用 Lean 重做 Lambda Calculus

以第 6 週的 Python 範例為起點，直接用 Lean 的函數寫出 λ 項，
並以化簡結果、編譯期斷言與定理驗證行為。
-/

namespace Week14

section BetaReduction

theorem identity_beta {α : Type} (a : α) :
    (fun x : α => x) a = a := rfl

-- 用 calc 把兩次 β 化簡拆開，每一行各自交給 Lean 檢查。
theorem first_argument_beta {α β : Type} (a : α) (b : β) :
    (fun (x : α) (_ : β) => x) a b = a := by
  calc
    (fun (x : α) (_ : β) => x) a b = (fun _ : β => a) b := rfl
    _ = a := rfl

-- y 是外部上下文中的變數。代入後，內層函數仍回傳外部的 y。
theorem capture_avoided {α : Type} (y : α) :
    (fun (x : α) (_ : α) => x) y = (fun _y₁ : α => y) := rfl

-- 同名的內層 x 遮蔽外層 x。兩個 x 各自指向自己的綁定位置。
set_option linter.unusedVariables false in
theorem shadowing {α : Type} (a : α) :
    (fun (x : α) (x : α) => x) a = (fun x : α => x) := rfl

theorem alpha_equivalence {α : Type} :
    (fun x : α => x) = (fun z : α => z) := rfl

theorem reduce_under_lambda {α : Type} :
    (fun x : α => (fun y : α => y) x) = (fun x : α => x) := rfl

#reduce (fun (x : Nat) (_ : Nat) => x) 7 99
#reduce (fun (x : Nat) (_ : Nat) => x) 7

end BetaReduction

section ChurchBooleans

abbrev Selector (α : Type) := α → α → α

def chooseTrue {α : Type} : Selector α := fun t _ => t

def chooseFalse {α : Type} : Selector α := fun _ f => f

def churchNot {α : Type} (p : Selector α) : Selector α := fun t f => p f t

def churchAnd {α : Type} (p q : Selector α) : Selector α :=
  fun t f => p (q t f) f

def churchOr {α : Type} (p q : Selector α) : Selector α :=
  fun t f => p t (q t f)

def observeBool (p : Selector Bool) : Bool := p true false

theorem church_not_true {α : Type} :
    churchNot (chooseTrue : Selector α) = chooseFalse := rfl

theorem church_and_true {α : Type} (q : Selector α) (t f : α) :
    churchAnd chooseTrue q t f = q t f := rfl

theorem church_or_false {α : Type} (q : Selector α) (t f : α) :
    churchOr chooseFalse q t f = q t f := rfl

#guard chooseTrue "a" "b" == "a"
#guard chooseFalse "a" "b" == "b"
#guard observeBool (churchNot chooseTrue) == false
#guard observeBool (churchNot chooseFalse) == true
#guard observeBool (churchAnd chooseTrue chooseTrue) == true
#guard observeBool (churchAnd chooseTrue chooseFalse) == false
#guard observeBool (churchAnd chooseFalse chooseTrue) == false
#guard observeBool (churchAnd chooseFalse chooseFalse) == false
#guard observeBool (churchOr chooseTrue chooseTrue) == true
#guard observeBool (churchOr chooseTrue chooseFalse) == true
#guard observeBool (churchOr chooseFalse chooseTrue) == true
#guard observeBool (churchOr chooseFalse chooseFalse) == false

end ChurchBooleans

section ChurchNumerals

abbrev Numeral (α : Type) := (α → α) → α → α

def zero {α : Type} : Numeral α := fun _ x => x

def next {α : Type} (n : Numeral α) : Numeral α :=
  fun f x => f (n f x)

def one {α : Type} : Numeral α := next zero

def two {α : Type} : Numeral α := next one

def three {α : Type} : Numeral α := next two

def add {α : Type} (m n : Numeral α) : Numeral α :=
  fun f x => m f (n f x)

def multiply {α : Type} (m n : Numeral α) : Numeral α :=
  fun f x => m (n f) x

def observeNat (n : Numeral Nat) : Nat := n Nat.succ 0

-- 對任意 f 和 x 驗證套用次數，也保留第 6 週的純 λ 結果。
theorem one_plus_two {α : Type} (f : α → α) (x : α) :
    add one two f x = f (f (f x)) := by
  calc
    add one two f x = one f (two f x) := rfl
    _ = f (f (f x)) := rfl

theorem two_times_two {α : Type} (f : α → α) (x : α) :
    multiply two two f x = f (f (f (f x))) := rfl

theorem add_zero_left {α : Type} (n : Numeral α) (f : α → α) (x : α) :
    add zero n f x = n f x := rfl

theorem multiply_zero_left {α : Type} (n : Numeral α) (f : α → α) (x : α) :
    multiply zero n f x = x := rfl

#guard observeNat zero == 0
#guard observeNat (next two) == 3
#guard observeNat (add one two) == 3
#guard observeNat (multiply two two) == 4
#guard observeNat (multiply zero three) == 0
#guard (three (fun s : String => s ++ "!") "Lean") == "Lean!!!"

#eval IO.println s!"Church 1 + 2 = {observeNat (add one two)}"
#eval IO.println s!"Church 2 * 2 = {observeNat (multiply two two)}"
#eval three (fun s : String => s ++ "!") "Lean"

end ChurchNumerals

section ChurchPairs

/-- 將兩個值交給選擇函數。輸入兩值的型別可以不同。 -/
def encodePair {α β ρ : Type} (a : α) (b : β) :
    (α → β → ρ) → ρ :=
  fun select => select a b

theorem pair_first {α β : Type} (a : α) (b : β) :
    encodePair a b (fun first _ => first) = a := rfl

theorem pair_second {α β : Type} (a : α) (b : β) :
    encodePair a b (fun _ second => second) = b := rfl

#guard encodePair "Lean" (14 : Nat) (fun first _ => first) == "Lean"
#guard encodePair "Lean" (14 : Nat) (fun _ second => second) == 14

end ChurchPairs

-- 在無型 λ 演算中，可寫 Ω = (λx. x x) (λx. x x)。
-- 在 Lean 中，x x 要求 x 同時是函數與其輸入，會遇到循環型別約束。
#guard_msgs (drop info) in
#check_failure (fun x => x x) (fun x => x x)

-- 用有型的引數驗證「函數本體沒有使用引數」。
theorem ignore_typed_argument {α β : Type} (a : α) (b : β) :
    (fun _ : β => a) b = a := rfl

#eval IO.println "ALL GUARDS PASSED"

end Week14
