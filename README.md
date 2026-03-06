# Unity 6 向け 2D ピクセルアート風モザイクシェーダー

このリポジトリには、**URP** と **Built-in Render Pipeline** の両方で使える
2Dピクセル化（モザイク）シェーダーを用意しています。

最新版では、**ワールド座標ベースでグリッド量子化**するため、
オブジェクトを回転させてもピクセルグリッドの向きが斜めに追従しません。

- URP用: `Assets/Shaders/PixelArtMosaic2D.shader`
- Built-in用: `Assets/Shaders/PixelArtMosaic2D_BuiltIn.shader`

---

## どちらを使うべき？

1. Unity の `Project Settings > Graphics` を開く
2. 使用中の Render Pipeline を確認する

- **URP Asset が設定されている** → `Custom/PixelArtMosaic2D` を使用
- **未設定（Built-in）** → `Custom/PixelArtMosaic2D_BuiltIn` を使用

> パイプラインが一致しないシェーダーは正常動作しません。

---

## セットアップ手順（Sprite Renderer）

1. 対象パイプラインに合うシェーダーで Material を作成
   - URP: Shader = `Custom/PixelArtMosaic2D`
   - Built-in: Shader = `Custom/PixelArtMosaic2D_BuiltIn`
2. Sprite Renderer の **Material** にその Material を割り当て
3. Material の `Pixel Block Size` を上げて見た目を調整
   - 目安: 2〜6 = 軽いピクセル化、8〜16 = 強め、20以上 = 粗い
4. 回転しても軸を固定したい場合は `World Pixel Size` を調整
   - 目安: 0.02〜0.2（ワールド単位）

---

## セットアップ手順（UI Image）

1. 同様に Material を作成
2. UI の `Image` コンポーネントの **Material** に割り当て
3. `Pixel Block Size` を調整
4. 必要に応じて `World Pixel Size` を調整

---

## 動かない時のチェックリスト

1. Render Pipeline とシェーダー種別（URP/Built-in）が一致しているか
2. Sprite Renderer / Image に Material が正しく割り当てられているか
3. `Pixel Block Size` が 1 より大きいか（例: 4, 8, 12）
4. スプライト Import Settings が `Filter Mode = Point (no filter)` になっているか
5. Gameビュー倍率やカメラ距離で差が見えづらくなっていないか

---

## パラメータ

- `Texture` (`_MainTex`): 元画像（Sprite Rendererでは通常自動供給）
- `Tint` (`_Color`): 色乗算
- `Pixel Block Size (Legacy UV)` (`_BlockSize`): 微分が不安定な場合のフォールバック用UV量子化サイズ
- `World Pixel Size` (`_WorldBlockSize`): ワールド座標ベースのグリッドサイズ（回転してもグリッド方向固定）

---

## 実装上のメモ

- 通常は **ワールド座標ベース** で量子化します。
- そのため、オブジェクト回転時もピクセルグリッド方向はワールド基準で固定されます。
- 微分が壊れる特殊ケースでは、破綻防止のためUV量子化にフォールバックします。
- 「画面全体を固定解像度化」したい場合は、RenderTexture を挟む
  ポストプロセス方式（低解像度RTに描画→拡大）が適しています。
