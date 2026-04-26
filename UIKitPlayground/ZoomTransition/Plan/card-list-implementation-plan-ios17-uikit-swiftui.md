# Card List 実装プラン: iOS17+ / UIKit + SwiftUI混合

## 結論
このパターンでは、画面 UI は `SwiftUI`、画面遷移と dismiss gesture は `UIKit` container が持つ構成が最適です。`iOS17` の SwiftUI paging API を使える一方、custom transition の source view を SwiftUI から UIKit に橋渡しする必要があり、4案の中で最も複雑です。

## 採用方針
- 一覧フロー全体は `UINavigationController` を `.fullScreen` で `present` する
- 一覧画面は `UIHostingController<CardListScreen>`
- 詳細画面は `CardDetailContainerViewController` に `UIHostingController<CardPagerScreen>` を内包する
- custom zoom transition 自体は UIKit で実装する
- SwiftUI card view と UIKit animator の橋渡しに `CardTransitionViewRegistry` を置く
- 状態は `CardFlowStore` に集約し、`selectedCardID` と `currentCardID` を一元管理する

## 画面構成
- `CardListHostingController`
- `CardListScreen`
- `CardGridCellView`
- `CardDetailContainerViewController`
- `CardPagerScreen`
- `CardPageIndicatorView`
- `CardFlowStore`
- `CardTransitionViewRegistry`
- `CardZoomTransitionController`

## 実装詳細
### 一覧画面
- UIKit 側で navigation bar を持ち、title と close button を設定する
- SwiftUI 側は `ScrollView` + `LazyVGrid(columns: 2)` で card 一覧を描画する
- 各 card に invisible な `UIViewRepresentable` を重ね、対応する `UIView` を `CardTransitionViewRegistry` に登録する
- card tap 時は `selectedCardID` を更新し、詳細 container を `present` する

### 詳細画面
- SwiftUI 側は `ScrollView(.horizontal)` + `LazyHStack` を使う
- `scrollTargetLayout()` と `scrollTargetBehavior(.viewAligned(limitBehavior: .always))` で snapping を実装する
- `scrollPosition(id:)` で現在 page を `currentCardID` と双方向同期する
- card の横幅は container 幅より少し狭くし、`safeAreaPadding(.horizontal, ...)` で隣接 card の端を見せる
- indicator は SwiftUI の button 群で実装し、tap で `currentCardID` を更新してスクロールする

### Transition bridge
- `CardTransitionViewRegistry` は `Card.ID -> Weak<UIView>` を保持する
- 一覧と詳細の card view が再描画されるたびに registry を更新する
- animator は registry から present 元 / dismiss 先の `UIView` を引き、snapshot animation を行う
- dismiss 前に一覧側へ `listScrollTargetID` を送って source card を materialize させ、その後に animation を開始する

### Swipe-down dismiss
- background tap と縦 pan は UIKit container 側で受ける
- SwiftUI の横 paging gesture と競合させないため、interactive dismiss の開始判定は UIKit gesture delegate で行う
- dismiss 中に必要な transform や backdrop alpha は container view で制御する

## 実装ステップ
1. `CardFlowStore` と `CardTransitionViewRegistry` を定義する
2. 一覧 `SwiftUI` 画面を `UIHostingController` で組み込む
3. 詳細 `SwiftUI` pager と indicator を実装する
4. registry を経由して解決する custom zoom transition を実装する
5. UIKit container に background tap / swipe-down dismiss を実装する
6. source view 再解決と offscreen scroll の同期を調整する
7. SwiftUI 再描画時の registry 破損を確認する

## テスト観点
- 一覧 tap から正しい card が初期表示される
- 詳細で page を変更したあとも dismiss 先が現在 card に追従する
- SwiftUI 再描画後も registry が古い `UIView` を握らない
- 横 paging 中に縦 dismiss が誤発火しない

## リスクと判断
- SwiftUI と UIKit の責務境界が多く、実装難度と保守難度は 4 案で最も高いです
- `iOS17+` で SwiftUI UI を使いたいが、zoom transition は UIKit custom で厳密に制御したい場合にのみ選ぶべきです
- 新規機能を長期保守する前提なら、他案より優先度は下がります

