# Card List 実装プラン: iOS18+ / UIKitのみ

## 結論
このパターンでは、画面 UI は `UIKit` に統一しつつ、zoom transition だけ `iOS18` 標準 API を使う構成が最適です。dismiss 時の reverse zoom animation も標準 API に含めて扱えるため、既存 UIKit アプリへの組み込みやすさと transition 実装コストの低さのバランスが良く、4案の中では最も現実的です。

## 採用方針
- 一覧画面は `UINavigationController` を `.fullScreen` で `present` する
- 一覧は `UICollectionViewCompositionalLayout` による 2 カラム grid を採用する
- 詳細は `UICollectionView` ベースの横 paging とする
- zoom transition は `preferredTransition = .zoom(options:sourceViewProvider:)` を使う
- transition source 解決は `Card.ID` ベースで行い、Apple 推奨どおり `UIView` や `IndexPath` を capture しない

## 画面構成
- `CardListViewController`
- `CardListCell`
- `CardPagerViewController`
- `CardPagerCell`
- `CardFlowCoordinator`
- `CardTransitionSourceResolver`

## 実装詳細
### 一覧画面
- `UINavigationController(rootViewController: CardListViewController())` を `.fullScreen` で表示する
- title と close button を navigation bar に載せる
- `UICollectionViewDiffableDataSource` で card の可変件数に対応する
- cell 内には transition source として返す `cardContentView` を定義する

### 詳細画面
- `UICollectionViewFlowLayout` を横スクロールで使い、card の左右端が見える item 幅にする
- `UIPageControl` と現在 index を同期する
- background tap で `dismiss(animated: true)` する
- swipe-down / background tap による dismiss animation は標準 zoom transition に任せる
- custom `UIPanGestureRecognizer` や `UIPercentDrivenInteractiveTransition` は実装しない

### Zoom transition
- 詳細画面生成時に `preferredTransition` を設定する
- `sourceViewProvider` は present 時も dismiss 時も呼ばれるため、closure 内では毎回 `currentCardID` から一覧側 view を引き直す
- dismiss 前に一覧を `currentCardID` まで scroll し、`layoutIfNeeded()` 後に `cardContentView` を返せる状態を作る
- detail 側で page が変わるたびに `currentCardID` を更新する
- transition 実装は標準 API に任せ、独自 animator は作らない
- swipe-down / background tap で dismiss される場合も reverse zoom animation の個別実装は不要

## 実装ステップ
1. `Card` モデル、`currentCardID`、一覧の source view 解決 API を定義する
2. 一覧 grid を実装する
3. 詳細 pager、indicator、current page 同期を実装する
4. `preferredTransition` を組み込み、present / dismiss を標準 zoom に置き換える
5. background tap 導線と標準 dismiss フローを接続する
6. offscreen scroll、rotation、連打耐性を調整する
7. UI test を追加する

## テスト観点
- 一覧 tap から `preferredTransition` の zoom で詳細が開く
- 詳細で page を変更後に dismiss しても、現在 card へ zoom back する
- source cell が offscreen でも dismiss 前 scroll で正しく復元できる
- swipe-down と横 paging の gesture 競合がない

## リスクと判断
- `iOS18+` に限定できるなら、この案が最も低コストで堅牢です
- UI はすべて UIKit のままなので、既存 UIKit ベースの画面構成や coordinator と自然に接続できます
- dismiss animation を自前で持たないため、transition まわりの保守コストも最小です
- feature 単位で最低 OS を上げられるなら、最優先で検討すべき案です

## 参考 API
- `preferredTransition`: https://developer.apple.com/documentation/uikit/uiviewcontroller/preferredtransition
- `zoom(options:sourceViewProvider:)`: https://developer.apple.com/documentation/uikit/uiviewcontroller/transition/zoom(options:sourceviewprovider:)
