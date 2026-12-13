# Lean 4 證明練習｜我如何證明 `P ∧ Q ↔ Q ∧ P`

這次我用 Infoview 的目標格式來讀證明。看到 `↔`，我先問自己兩個方向各要交出什麼。看到 `→`，我把前提當成函數的輸入。看到 `∧`，我就按目標的順序填入兩份證據。這個讀法讓我能解釋為什麼同一句 `constructor` 在不同位置會做不同的事。

## 一、這個定理證明了什麼？

我選的是命題邏輯的**合取交換律**。給定任意兩個命題 `P` 和 `Q`，「`P` 且 `Q`」與「`Q` 且 `P`」在邏輯上等價。兩邊要求的證據相同，排列順序不同。只要拿到其中一邊的證明，就能把裡面的兩份證據重新排列，得到另一邊的證明。

`↔` 讀作「若且唯若」，所以我需要交出兩個方向的證明。

| 方向 | 假設手上已有 | 必須交出的證明 |
| --- | --- | --- |
| 正向 | `h : P ∧ Q` | `Q ∧ P` |
| 反向 | `h : Q ∧ P` | `P ∧ Q` |

`P Q : Prop` 表示 `P`、`Q` 是任意命題。這行宣告本身沒有提供任何證據。每個方向的 `h` 是該方向的局部假設，就像函數的參數。正向和反向可以都取名 `h`，因為它們各自在自己的分支內使用。

## 二、Lean 4 證明程式

```lean
theorem and_comm_demo (P Q : Prop) : P ∧ Q ↔ Q ∧ P := by
  constructor
  · intro h
    constructor
    · exact h.right
    · exact h.left
  · intro h
    constructor
    · exact h.right
    · exact h.left
```

`by` 進入 tactic 模式。每個 `·` 聚焦於一個子目標，縮排表示它屬於哪個分支。

## 三、我怎麼讀每一步？

### 1. 外層的 `constructor` 建立兩個方向

一開始的目標是 `⊢ P ∧ Q ↔ Q ∧ P`，其中 `⊢` 右邊表示目前要交出的證明型別。由於最外層是 `↔`，第一個 `constructor` 使用 `Iff.intro`，留下兩個子目標。

```text
⊢ (P ∧ Q) → (Q ∧ P)
⊢ (Q ∧ P) → (P ∧ Q)
```

寫完第一個方向後，第二個仍需要證明。兩個方向具備之後，才能組成原本要求的等價證明。

### 2. 正向從 `P ∧ Q` 得到 `Q ∧ P`

`intro h` 把蘊含式左邊的證明收進局部假設。此時手上有 `h : P ∧ Q`，目前的目標變成 `⊢ Q ∧ P`。

這次目標的最外層是 `∧`，因此 `constructor` 使用 `And.intro`，依序要求 `⊢ Q` 和 `⊢ P`。`h.right : Q` 正好能填第一格，`h.left : P` 能填第二格。兩個 `exact` 分別把型別符合的證明交給當前目標。

下面是正向分支的目標示意。表中的「剩餘目標」只列這個分支，外層的反向分支仍要另外完成。

| 執行完的指令 | 手上的局部假設 | 正向分支的剩餘目標 |
| --- | --- | --- |
| `intro h` | `h : P ∧ Q` | `⊢ Q ∧ P` |
| `constructor` | `h : P ∧ Q` | 先 `⊢ Q`，再 `⊢ P` |
| `exact h.right` | `h : P ∧ Q` | `⊢ P` |
| `exact h.left` | 這個分支完成 | 無 |

### 3. 反向從 `Q ∧ P` 得到 `P ∧ Q`

第二個分支的 `intro h` 給我的是 `h : Q ∧ P`，目標是 `⊢ P ∧ Q`。拆開後先要 `P`，再要 `Q`。此時 `h.right : P`，而 `h.left : Q`，所以同樣先寫 `exact h.right`，再寫 `exact h.left`。

| 分支 | `h.left` 的型別 | `h.right` 的型別 | 填入目標的順序 |
| --- | --- | --- | --- |
| 正向 `h : P ∧ Q` | `P` | `Q` | `h.right` 交給 `Q`，`h.left` 交給 `P` |
| 反向 `h : Q ∧ P` | `Q` | `P` | `h.right` 交給 `P`，`h.left` 交給 `Q` |

我理解到，`left` 和 `right` 取的是**假設裡的左右位置**。兩個分支的寫法相同，但 `h` 的型別不同，所以取出的證據型別也不同。

## 四、為什麼這樣就算證明完畢？

《用 Lean 學 AI 數學證明》第 3.3 節談到 Curry–Howard 對應，也就是**命題即型別，證明即項**。以這題來說，`P ∧ Q ↔ Q ∧ P` 是我要交出的型別。`P ∧ Q → Q ∧ P` 的證明是一個函數，輸入一份 `P ∧ Q` 的證明，輸出一份 `Q ∧ P` 的證明。反向也要交出一個函數。

把 `by` 裡逐步構造的內容直接寫成證明項，可以得到下面這個等價寫法。minilib 在 `Minilib/Logic.lean` 裡的 `and_comm` 使用同樣的思路，把兩個方向寫成函數，再用尖括號組起來。這裡把建構子明確寫出來，方便對照外層和內層的 `constructor`。

```lean
theorem and_comm_demo_term (P Q : Prop) : P ∧ Q ↔ Q ∧ P :=
  Iff.intro
    (fun h : P ∧ Q => And.intro h.right h.left)
    (fun h : Q ∧ P => And.intro h.right h.left)
```

第一個函數有 `(P ∧ Q) → (Q ∧ P)` 的型別，第二個函數有 `(Q ∧ P) → (P ∧ Q)` 的型別。這剛好符合 `Iff.intro` 所需的兩個參數，因此組合後的證明項具有 `P ∧ Q ↔ Q ∧ P` 的型別。

**證明完成的依據是兩個方向都已交出，且 Lean 核心（kernel）確認整個證明項的型別符合定理宣告。** Tactic 負責構造證明項。每個 `exact` 填完一個子目標。這份證明沒有用 `sorry` 留下缺口，也不需要先決定 `P`、`Q` 的真值。

如果把正向分支的第一個 `exact h.right` 改成 `exact h.left`，當時的目標是 `Q`，但 `h.left` 的型別是 `P`。Lean 無法把這份證據填入要求 `Q` 的位置，會回報型別不符。這也說明了為什麼必須照目標所要求的順序，交出正確的兩份證據。

## 五、參考 Week 12 的解法，把重複步驟寫成引理

我在 Week 12 範例的 `Proofs/AndOr.lean` 看到另一種組織方式。先證明「給我一個合取的證明，我就能換順序」，接著在 `↔` 的兩個方向重複使用這條引理。下面用 `rcases` 把證據命名，再用 `And.intro` 按順序組回去。原始範例可對照 [Week 12 的 Proofs/AndOr.lean](https://github.com/VinsOrl/_alg/blob/main/homework/week12/Proofs/AndOr.lean)。

```lean
theorem swap_and_evidence (A B : Prop) (h : A ∧ B) : B ∧ A := by
  rcases h with ⟨ha, hb⟩
  exact And.intro hb ha

theorem and_comm_from_swap (P Q : Prop) : P ∧ Q ↔ Q ∧ P := by
  constructor
  · exact swap_and_evidence P Q
  · exact swap_and_evidence Q P
```

`swap_and_evidence P Q` 只填了兩個命題參數，還等著接收 `h : P ∧ Q`，因此它的型別就是 `(P ∧ Q) → (Q ∧ P)`。反過來傳入 `Q P`，就得到另一個方向需要的函數。我因此看懂了為什麼這版可以直接用 `exact`。它一次交出整個函數，第二節的寫法則先用 `intro h` 接收參數，再一步步寫出函數的內容。

## 六、如何開啟與驗證專案

| 檔案 | 用途 |
| --- | --- |
| `Proofs/AndComm.lean` | 合取交換律的 tactic、證明項與引理寫法 |
| `Proofs.lean` | Lake 建置入口，匯入證明模組 |
| `lakefile.toml` | 定義 `lake build` 要建置的 `Proofs` 函式庫 |
| `lean-toolchain` | 將專案的 Lean 版本固定為 4.36.0 |
| `lake-manifest.json` | 由 Lake 產生，記錄專案的套件依賴 |
| `.gitignore` | 排除本機的 `.lake/` 建置目錄 |
| [NOTES.md](NOTES.md) | 專案範圍、建置結果與錯誤驗證 |
| [PROMPTING.md](PROMPTING.md) | 這次的提問、參考來源與工作紀錄 |

1. 安裝 VS Code 和官方 Lean 4 擴充套件，依設定導引完成 Lean 安裝。
2. 解壓縮後，在 VS Code 開啟 `Lean_AndComm_Full` 資料夾。
3. 在這個資料夾的終端機執行以下指令。第一行顯示 Lean 版本，第二行檢查整個專案。

```sh
lean --version
lake build
```

若只想檢查證明檔，可以執行 `lake env lean Proofs/AndComm.lean`。也可以在 VS Code 打開 `Proofs/AndComm.lean`，把游標放到 `intro h` 或 `exact h.right` 的下一行縮排處，對照 Infoview 中的假設與目標。若要附上驗證畫面，可以截下本機成功建置後的終端機，以及 Infoview 顯示正向分支目標的畫面。

若想檢查證明使用了哪些公理，可以在 `Proofs/AndComm.lean` 底部暫時加上這三行，再執行單檔檢查。

```lean
#print axioms and_comm_demo
#print axioms and_comm_demo_term
#print axioms and_comm_from_swap
```

### 實際驗證結果

用 Lean 4.36.0 執行 `lake build`，`Proofs.AndComm` 與 `Proofs` 皆建置成功。單獨檢查 `Proofs/AndComm.lean` 也已通過。`#print axioms` 顯示上述三個版本都沒有公理依賴。

我另外在暫存副本裡把正向的第一個 `exact h.right` 改成 `exact h.left`。Lean 回報型別不符，指出手上的證據型別為 `P`，當前目標要求 `Q`。

## 七、我看懂了什麼？

原本我會把「證明完畢」理解成推到最後一行。這題讓我能說出那一行究竟完成了什麼。正向的最後一行交出 `P` 的證明，補齊 `Q ∧ P`。反向的最後一行交出 `Q` 的證明，補齊 `P ∧ Q`。兩個方向各自是一個證明轉換函數。Lean 核心檢查這兩個函數組起來確實有 `P ∧ Q ↔ Q ∧ P` 的型別，所以定理成立。

## 八、參考資料

- minilib 的 `Minilib/Logic.lean` 提供本題的 `and_comm` 證明項。[GitHub 專案](https://github.com/ccc-lean/lean-minilib/) · [邏輯模組](https://github.com/ccc-lean/lean-minilib/blob/main/Minilib/Logic.lean)
- minilib 書的 Logic 章把 Lean 證明項和紙筆推導放在一起對照。[原教材網址](https://ccc-lean.github.io/lean-minilib-books/book/html/Logic.html) · [GitHub 章節原文](https://github.com/ccc-lean/lean-minilib-books/blob/main/md/minilib/Logic.md)
- 《用 Lean 學 AI 數學證明》第 3.3 節說明命題與證明項的對應，第 4.2 節介紹邏輯連接詞與 tactic。[第 3.3 節](https://github.com/cccbook/cccbook2026/blob/main/%E9%9B%BB%E8%85%A6/%E6%95%B8%E5%AD%B8/%E7%94%A8Lean%E5%AD%B8AI%E6%95%B8%E5%AD%B8%E8%AD%89%E6%98%8E/03.3-%E5%91%BD%E9%A1%8C%E5%8D%B3%E5%9E%8B%E5%88%A5%EF%BC%9A%E8%AD%89%E6%98%8E%E5%8D%B3%E9%A0%85.md) · [第 4.2 節](https://github.com/cccbook/cccbook2026/blob/main/%E9%9B%BB%E8%85%A6/%E6%95%B8%E5%AD%B8/%E7%94%A8Lean%E5%AD%B8AI%E6%95%B8%E5%AD%B8%E8%AD%89%E6%98%8E/04.2-%E5%9F%BA%E7%A4%8E%E9%82%8F%E8%BC%AF%E8%88%87tactic%E8%AD%89%E6%98%8E.md)
- 《用 Lean 學數學》第 2.3 節把蘊含解釋成證明之間的函數，並說明如何證明等價的兩個方向。[第 2.3 節](https://github.com/cccbook/cccbook2026/blob/main/%E9%9B%BB%E8%85%A6/%E6%95%B8%E5%AD%B8/%E7%94%A8Lean%E5%AD%B8%E6%95%B8%E5%AD%B8/02.3-%E8%98%8A%E5%90%AB%E8%88%87%E7%AD%89%E5%83%B9.md)
- Lean 官方文件說明 `And.intro`、`Iff.intro` 與 tactic 模式。[Logical Connectives](https://lean-lang.org/doc/reference/latest/Basic-Propositions/Logical-Connectives/) · [Tactics](https://lean-lang.org/theorem_proving_in_lean4/Tactics/)
- Lean 官方安裝指引。[建議安裝方式](https://lean-lang.org/install/) · [手動安裝](https://lean-lang.org/install/manual/)
- Week 12 範例提供以目標狀態逐步說明證明的編排。[Week 12 README](https://github.com/VinsOrl/_alg/tree/main/homework/week12)
