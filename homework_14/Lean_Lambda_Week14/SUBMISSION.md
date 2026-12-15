# 第 14 週作業繳交說明

- **選題**　第 1 題「用 Lean 重做 Lambda Calculus」
- **主程式**　[LambdaCalculus.lean](LambdaCalculus.lean)
- **執行方式**　解壓縮後，在含有 `lakefile.toml` 的資料夾執行 `lake build`。
- **驗證紀錄**　[verification.txt](verification.txt)

## 可貼到作業平台的介紹

本次作業延續第 6 週的 Python Lambda Calculus 專案，將其中的 β 化簡、變數捕獲、同名變數遮蔽、Church 布林與 Church 數字範例改寫成 Lean 函數。我用 `#reduce` 觀察化簡結果，再用 `calc` 和 `rfl` 讓 Lean 檢查每一步化簡是否成立。

例如，Church 加法 `1 + 2` 化簡後會把任意函數套用三次。使用自然數後繼函數和起始值 0 可以觀察到結果 3。專案也用 Ω 展示兩週實作的差異：Python 版在步數上限停止，Lean 原生寫法中的自我套用則會在型別檢查時被拒絕。

專案依照課程參考範例採用 Lean 原生函數。附上的 Lean 4.36.0 執行紀錄顯示，16 個定理、20 項範例檢查及 1 項預期型別拒絕檢查均通過。各例子的解釋與第 6 週對照見 [README.md](README.md)。

[課程第 14 週 Lean 參考專案](https://github.com/ccc115a/alg/tree/main/_more/homework/week14-lean)
