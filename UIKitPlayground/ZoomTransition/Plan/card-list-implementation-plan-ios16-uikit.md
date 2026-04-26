# Card List 実装プラン: iOS16+ / UIKitのみ

## 結論
このパターンでは、一覧と詳細をともに `UIKit` で構成し、`UIViewControllerTransitioningDelegate` を用いた custom zoom transition を独自実装する構成が最適です。`iOS16+` を維持できる点が最大の利点ですが、4案の中では transition と dismiss 制御の実装コストが高めです。

## 採用方針
- 一覧画面は `UINavigationController` を `.fullScreen` で `present` する
- 一覧は `UICollectionViewCompositionalLayout` による 2 カラム grid を採用する
- 詳細は `UICollectionView` ベースの横 paging とし、隣接カードの端を見せる
- 詳細遷移は `present` / `dismiss` とも custom zoom transition で統一する
- カードの同一性は `Card.ID` を唯一のキーにし、`UIView` や `IndexPath` を直接保持しない

## 画面構成
- `CardListViewController`
- `CardListCell`
- `CardPagerViewController`
- `CardPagerCell`
- `CardFlowCoordinator`
- `CardZoomTransitionController`
- `CardZoomPresentAnimator`
- `CardZoomDismissAnimator`
- `CardDismissInteractionController`

## 実装詳細
### 一覧画面
- `UINavigationController(rootViewController: CardListViewController())` を `.fullScreen` で表示する
- navigation bar に title と close button を置く
- `UICollectionViewDiffableDataSource` を使い、カード件数の可変に強い構成にする
- 2 カラムは `UICollectionViewCompositionalLayout` で組み、cell 内に transition 基準用の `cardContentView` を持たせる
- card tap 時に `selectedCardID` を更新し、詳細画面を `present` する

### 詳細画面
- `UICollectionViewFlowLayout` を横スクロールで使う
- card 幅は `view.bounds.width - horizontalInset * 2 - peekWidth` とし、左右の端が見える余白を確保する
- `minimumLineSpacing` を設けてカード間の分離を明確にする
- `scrollViewWillEndDragging` で中央 card に snap させる
- 現在表示中 index と `UIPageControl` を同期し、indicator tap で `scrollToItem` する
- navigation bar は持たせず、背景 tap と縦 pan で dismiss できるようにする

### Zoom transition
- present 時は一覧 cell の `cardContentView` を snapshot 化し、詳細初期 card の frame へ補間する
- dismiss 時は詳細の現在 card から一覧側の対応 card へ戻す
- dismiss 前に一覧を `selectedCardID` まで非アニメーションで scroll し、`layoutIfNeeded()` 後に target cell を解決する
- source / destination view の解決は `Card.ID` 経由で行い、reuse に強くする

### Swipe-down dismiss
- `UIPanGestureRecognizer` を詳細 root view に追加する
- 横 paging と競合しないよう、縦方向優位の gesture のみ開始する
- pan 中は card view を translate / scale し、背景 alpha を連動させる
- 閾値を超えた場合だけ `UIPercentDrivenInteractiveTransition` を完了する

## 実装ステップ
1. `Card` モデル、`CardFlowCoordinator`、`selectedCardID` の流れを定義する
2. 一覧 grid と close 導線を実装する
3. 詳細 pager、indicator、現在 index 同期を実装する
4. custom zoom present / dismiss を実装する
5. swipe-down interactive dismiss を実装する
6. offscreen cell、rotation、連打耐性を調整する
7. UI test を追加する

## テスト観点
- 一覧の任意 card から正しい初期 index で詳細が開く
- 詳細で別 card へ paging 後に dismiss すると、その card へ zoom back する
- source cell が一度 offscreen になっていても dismiss に失敗しない
- 横 swipe 中に縦 dismiss gesture が誤作動しない

## リスクと判断
- custom transition と interactive dismiss の組み合わせがこの案の最難所です
- UIKit だけで閉じるため既存 UIKit アプリには載せやすい一方、保守コストは高めです
- カード機能でも `iOS16` を維持したい場合の第一候補です

