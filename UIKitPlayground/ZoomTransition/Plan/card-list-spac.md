# 概要
本ドキュメントは、カードUIの一覧画面とカードUIの拡大表示の実装に伴う、
画面仕様を記載したドキュメントです。

# 前提
基本的にアプリ全体のサポートOSは `iOS16+` だが
以下の観点を鑑み、カードUIの機能のみ サポートOSを限定することも考慮し、最適な実装を行う。
- 実装コスト
- 保守コスト
- 安全性
- 堅牢性

# カードUIの一覧画面
- fullscreen / presentで表示される
- navigationBar / title / close button あり
- カードUIを一覧表示する
- scroll可能
- 横2列で表示
- カードUIの数は可変
- カードUIタップで詳細表示可能

# カードUIの拡大表示
## 画面要件
- カードUIの一覧を 拡大して表示する。
- horizontal paging にて、表示するカードUIを切り替え可能
- インジケーターあり / インジケータータップで、対象のカードUIにスクロールする
- 隣接する カードの端が画面上に表示される（1番目のカードを表示中 2番目のカードの左端が表示される。2番目のカードを表示中、1番目の右端、3番目の左端が画面に表示される）
- navigationBarなし

## 画面遷移要件
- 一覧表示にてタップされたカードが、初期表示される
- **一覧表示にてタップされたカードが zoom animation にて画面遷移・表示される**
- スワイプダウン / 背景タップでdismiss可能
- dismiss時も zoom animation にてdismissする

# 補足
## `iOS18+`の場合のzoom transition
`iOS18+` の場合、UIKit / SwiftUI の標準のAPIにてzoom animation を実装可能
**UIKit**:
- [preferredTransition](https://developer.apple.com/documentation/UIKit/UIViewController/preferredTransition)
- [zoom(options:sourceViewProvider:)](https://developer.apple.com/documentation/uikit/uiviewcontroller/transition/zoom(options:sourceviewprovider:))

**SwiftUI**:
- [NavigationTransition](https://developer.apple.com/documentation/swiftui/navigationtransition?ref=createwithswift.com)
- [zoom(sourceID:in:)](https://developer.apple.com/documentation/swiftui/navigationtransition/zoom(sourceid:in:))

## `iOS17+`の場合の SwiftUI の horizontal paging
`iOS17+`の場合、SwiftUIの標準APIにて horizontal paging を実装可能
- [containerRelativeFrame(_:alignment:)](https://developer.apple.com/documentation/SwiftUI/View/containerRelativeFrame(_:alignment:))
- [viewAligned](https://developer.apple.com/documentation/swiftui/scrolltargetbehavior/viewaligned)