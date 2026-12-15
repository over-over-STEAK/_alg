# 第 14 週 Lean 專案｜用 Lean 重做 Lambda Calculus

這份作業選擇第 1 題。我從第 6 週的 Python 解譯器挑出 β 化簡、變數捕獲、遮蔽、Church 布林與 Church 數字等例子，用 Lean 原生函數重寫。程式同時展示具體運算結果，並讓 Lean 檢查對任意合法型別、參數成立的等式。

## 一、怎麼執行

專案使用 Lean **4.36.0**，版本記錄在 `lean-toolchain`，沒有額外套件依賴。安裝 Lean 4 後，將 ZIP 解壓縮，用 VS Code 開啟含有 `lakefile.toml` 的資料夾，再在終端機執行：

```powershell
lake build
```

也可以直接在同一個資料夾檢查主程式並查看輸出：

```powershell
lean LambdaCalculus.lean
```

如果使用 VS Code 的 Lean 4 擴充套件，可以把游標移到 `#reduce` 或 `#eval` 行，從 Lean Infoview 查看結果。完整的實際執行紀錄見 [verification.txt](verification.txt)。

| 檔案 | 用途 |
| --- | --- |
| `LambdaCalculus.lean` | 定義、化簡示範、定理與檢查 |
| `lean-toolchain` | 固定 Lean 版本 |
| `lakefile.toml`、`lake-manifest.json` | Lake 專案與依賴資訊 |
| `verification.txt` | 當次編譯、直接執行的輸出 |

## 二、第 6 週的 Python 如何改成 Lean

| 概念 | 第 6 週 Python | 第 14 週 Lean |
| --- | --- | --- |
| 變數、抽象、套用 | `Var`、`Lam`、`App` 三種語法樹節點 | 直接用變數 `x`、抽象 `fun x => body`、套用 `f a` |
| β 化簡 | 正規序解譯器逐步代入 | 用 `#reduce` 觀察結果，用 `calc`、`rfl` 拆解並驗證等式 |
| 變數捕獲 | 先挑出新名稱，再執行安全代換 | 用 `capture_avoided` 驗證代入的外部變數仍指向原來的綁定 |
| Church 布林與數字 | 化簡並顯示純 λ 運算式 | 定義有型函數，使用具體輸入觀察，並寫出一般性定理 |
| Ω 自我套用 | 能解析，反覆化簡直到步數上限 | 型別檢查拒絕 `x x`，以 `#check_failure` 驗證 |

## 三、β 化簡和變數作用域

### 兩次 β 化簡

`(λx.λy.x) a b` 先以 `a` 代入 `x`，得到 `(λy.a) b`。第二次套用後得到 `a`。Lean 可以直接表達這兩步：

```lean
theorem first_argument_beta {α β : Type} (a : α) (b : β) :
    (fun (x : α) (_ : β) => x) a b = a := by
  calc
    (fun (x : α) (_ : β) => x) a b = (fun _ : β => a) b := rfl
    _ = a := rfl
```

`calc` 把中間結果寫進證明。每個 `rfl` 都由 Lean 檢查等號兩側是否定義性相等。在這個例子中，β 化簡就足以讓兩側一致。

### 捕獲與遮蔽

第 6 週的捕獲案例是 `(λx.λy.x) y`。外面的 `y` 作為引數代入後，結果相當於 `λy₁.y`。若把結果寫成 `λy.y`，就會把傳入的 `y` 誤解成新函數自己的參數。Lean 版的 `capture_avoided` 將外部 `y` 放在定理的上下文中，並驗證化簡後的函數仍回傳該值。執行 `#reduce (fun (x : Nat) (_ : Nat) => x) 7` 可以觀察到 `fun x => 7`。

`shadowing` 則故意寫兩個同名的 `x`。在 `(λx.λx.x) a` 中，內層的 `x` 遮蔽外層的 `x`，因此化簡結果是恆等函數 `λx.x`。另有 `alpha_equivalence` 驗證 `λx.x` 和 `λz.z` 的差異僅在綁定名稱。

## 四、用函數表示資料

### Church 布林

`Selector α` 的型別為 `α → α → α`。真值挑第一個候選，假值挑第二個。因此 `churchNot` 只需要交換兩個候選。程式用 `"a"` 和 `"b"` 觀察選擇行為，再用 Lean 的 `true`、`false` 讀出 `not`、`and`、`or` 的結果，逐一檢查真值表。

### Church 數字

`Numeral α` 的型別為 `(α → α) → α → α`。Church 2 將 `f` 套用兩次，也就是 `fun f x => f (f x)`。加法先讓 `n` 套用 `f`，再讓 `m` 接著套用 `f`。乘法把 `n f` 當成一組操作，再重複這一組 `m` 次。

| 運算 | β 化簡後的函數本體 | 觀察結果 |
| --- | --- | --- |
| `1 + 2` | `f (f (f x))` | 給 `Nat.succ` 與 `0`，得到 `3` |
| `2 × 2` | `f (f (f (f x)))` | 給 `Nat.succ` 與 `0`，得到 `4` |
| Church 3 套用字串函數 | 連續追加三次驚嘆號 | `"Lean!!!"` |

`one_plus_two` 和 `two_times_two` 的定理直接對任意 `f` 和 `x` 成立，數字與字串只是兩種可觀察的輸入。

### Church 配對

`encodePair a b` 把兩個值交給選擇函數。挑左值就得到 `a`，挑右值就得到 `b`。專案以 `String` 和 `Nat` 組成一對，分別取出 `"Lean"` 和 `14`，驗證兩個輸入可以有不同型別。

## 五、Ω 與型別檢查

第 6 週的 `Ω = (λx. x x) (λx. x x)` 每次 β 化簡都回到同一個 λ 項。搬到 Lean 時，`x x` 要求 `x` 同時是函數，也是自己能接收的引數。這會產生循環型別約束，因此 Lean 會在執行前拒絕這個寫法。專案用 `#check_failure` 確認這個例子確實無法通過型別檢查。

## 六、驗證結果

在 Lean 4.36.0 以 `lake build` 和 `lean LambdaCalculus.lean` 完成驗證。通過 **16 個定理、20 項 `#guard` 檢查、1 項預期型別失敗檢查**。主程式同時輸出 `7`、`fun x => 7`、Church 加法與乘法結果，以及最後的 `ALL GUARDS PASSED`。

`#reduce` 用來觀察化簡後的項。`#eval` 用來計算並顯示具體結果。`#guard` 檢查指定範例是否符合預期。`rfl` 則用在定理中，讓 Lean 檢查等式能否由定義性相等成立。第 6 週 GitHub 上的 Python 原版也以 `--self-test` 重新執行，11 項測試均通過。

## 參考資料

- [第 6 週 Python 原始程式](https://github.com/over-over-STEAK/_alg/blob/main/homework_6/lambda_ready.py)
- [第 6 週 Lambda Calculus 中文說明](https://github.com/over-over-STEAK/_alg/blob/main/homework_6/lambda_interpreter_guide.md)
- [課程第 14 週 Lean 參考專案](https://github.com/ccc115a/alg/tree/main/_more/homework/week14-lean)
