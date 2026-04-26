# Card List 実装プラン: iOS18+ / SwiftUIのみ

## 結論
このパターンでは、`NavigationStack`、`matchedTransitionSource`、`navigationTransition(.zoom)` を軸に、一覧から詳細までを `SwiftUI` だけで閉じる構成が最適です。`iOS18+` では zoom transition の dismiss animation も標準 API に内包される前提で設計できるため、4案の中では最も宣言的でコード量を抑えやすい構成です。

## 採用方針
- 一覧フロー入口は `fullScreenCover` で表示し、内部に `NavigationStack` を持つ
- 一覧画面は `ScrollView` + `LazyVGrid`
- 詳細画面は `ScrollView(.horizontal)` ベースの pager とする
- zoom transition は `matchedTransitionSource(id:in:)` と `navigationTransition(.zoom(sourceID:in:))` を使う
- 状態は `@Observable` な `CardFlowStore` に集約し、`currentCardID` と `listScrollTargetID` を管理する

## 画面構成
- `CardFlowRootView`
- `CardFlowStore`
- `CardListScreen`
- `CardGridCellView`
- `CardDetailScreen`
- `CardPageIndicatorView`

## 実装詳細
### 一覧画面
- `fullScreenCover` 内に `NavigationStack` を構成する
- toolbar に title と close button を置く
- `LazyVGrid` で 2 カラム表示し、各 card に `matchedTransitionSource(id:in:)` を付ける
- `NavigationLink` または `navigationDestination` で詳細へ遷移する
- 詳細 dismiss に備え、`listScrollTargetID` が更新されたら対象 card が表示される位置まで scroll する

### 詳細画面
- navigation bar は hidden にする
- `ScrollView(.horizontal)` + `LazyHStack` + `scrollTargetLayout()` を採用する
- `scrollTargetBehavior(.viewAligned(limitBehavior: .always))` で card 単位に吸着させる
- `scrollPosition(id:)` で現在 page と `currentCardID` を同期する
- card の横幅は container より少し狭くし、左右の card の端が見える構成にする
- indicator は SwiftUI button 群で実装し、tap で `currentCardID` を更新する

### Zoom transition
- 一覧 card には `matchedTransitionSource(id: card.id, in: namespace)` を付ける
- 詳細画面には `navigationTransition(.zoom(sourceID: flowStore.currentCardID, in: namespace))` を適用し、page 変更後の dismiss に追従させる
- dismiss 前に `listScrollTargetID = currentCardID` を更新し、source card が一覧に存在する状態を作ってから navigation を戻す
- swipe-down / background tap で dismiss する場合も、reverse zoom animation 自体は標準 API に任せる
- custom `DragGesture` で dismiss 進行率や reverse animation を自前制御しない

### Swipe-down / background tap
- dismiss animation は標準 zoom transition に含まれるため、個別の dismiss animator 実装は不要
- 背景 tap の導線が必要な場合のみ `dismiss()` を呼ぶトリガーを用意する
- swipe-down はシステム標準の interactive dismiss を前提にし、独自 gesture による reverse animation 制御は持たない

## 実装ステップ
1. `CardFlowStore` と `@Namespace` を定義する
2. 一覧 grid と close 導線を実装する
3. `NavigationStack` 上で zoom transition を組み込む
4. 詳細 pager、indicator、page 状態同期を実装する
5. background tap 導線と標準 dismiss フローを接続する
6. dismiss 前の list scroll 同期を調整する
7. 標準 zoom dismiss の挙動を確認する

## テスト観点
- 任意 card から正しい zoom transition で詳細へ遷移する
- page 移動後に dismiss した場合も現在 page の card へ戻る
- list 側 card が lazy unload されても dismiss 前 scroll で source が復元される
- swipe-down と横 paging が干渉しない

## リスクと判断
- dismiss animation を自前実装しないぶん、4案の中でも保守しやすい構成です
- zoom API と画面 UI をどちらも標準 `SwiftUI` に寄せられるため、全体の複雑さは低めです
- feature を `iOS18+` に切れるなら、SwiftUI 寄りのチームでは第一候補です

## 参考 API
- `NavigationTransition`: https://developer.apple.com/documentation/swiftui/navigationtransition
- `zoom(sourceID:in:)`: https://developer.apple.com/documentation/swiftui/navigationtransition/zoom(sourceid:in:)
