# Lean 證明與驗證筆記

## 專案範圍

主題為合取交換律 `P ∧ Q ↔ Q ∧ P`。`Proofs/AndComm.lean` 收錄同一個定理的三種寫法，以及引理 `swap_and_evidence`。`Proofs.lean` 匯入這個模組，讓 `lake build` 檢查其中的宣告。

## 驗證紀錄

| 檢查 | 實際結果 |
| --- | --- |
| `lean --version` | Lean 4.36.0 |
| `lake build` | `Proofs.AndComm` 與 `Proofs` 都建置成功 |
| `lake env lean Proofs/AndComm.lean` | 單檔檢查成功 |
| `#print axioms` | 三個合取交換律的版本均無公理依賴 |
| 在暫存副本將正向第一個 `exact h.right` 改為 `exact h.left` | Lean 回報型別錯誤。證據型別為 `P`，當前目標要求 `Q` |

## 建置設定

證明使用 Lean 4 內建的 `And`、`Iff` 與 tactic。minilib 和同學的 Week 12 作業是閱讀參考。`lake-manifest.json` 由 Lake 產生，此專案的外部套件清單為空。`.gitignore` 排除 Lake 的建置目錄 `.lake/`。
