# Project Harness

## Project Overview

- 現在は `my_flutter_application` のFlutterカウンターテンプレート。製品の目的・対象ユーザー・機能は [GOALS.md](GOALS.md) の未確認事項を参照。
- 2026-12-09実行確認: Flutter **3.47.7 stable** / Dart **3.13.5**。SDK固定ファイルはなく、更新を自動実行しない。
- `pubspec.yaml`: Dart `^3.13.5`、Flutter SDK、`cupertino_icons: ^1.0.8`。開発用は `flutter_test` と `flutter_lints: ^6.0.0`。
- `pubspec.lock`: cupertino_icons **1.0.9**、flutter_lints **6.0.0**。lockのFlutter下限は実行SDKバージョンではない。
- 構成済みPlatformは **Webのみ**。Android / iOS / desktopディレクトリなし。製品としての対応Platformは未確認。

## Architecture / Directory Responsibilities

| 場所・責務 | 現状 / 書くもの | 書かないもの |
|---|---|---|
| `lib/main.dart` | 起動、`MyApp`、MaterialApp・テーマ、`MyHomePage`のUI | 新しい外部APIアクセス、永続化処理、大量の業務ロジック |
| `_MyHomePageState`（同ファイル） | `setState`による画面内カウンター状態と加算 | アプリ全体のデータ管理を無制限に集約しない |
| `test/` | 現在はカウンター操作のWidgetテスト1件。追加するロジック・状態のUnitテスト、画面・操作のWidgetテスト | production secret、実サービスへの無制御な依存 |
| `web/` | HTML起動ページ、manifest、アイコン | Dartの業務ロジック、ビルド出力の手動コピー |
| `docs/` | 元資料、必要になった機能仕様 | ビルド生成物 |
| `harness/` | 実行ログ、必要になった大きな変更の詳細計画 | アプリコード、SDK生成物 |

`lib/`にサブディレクトリはない。Navigationは`MaterialApp.home`のみで画面遷移未実装。DI、独立したDomain / ViewModel / Repository / Service / Data Source、API、DB、永続化、Firebase / Supabaseは未導入。

今の`setState`を維持する。要件で必要になった責務だけ分離し、候補は **View → ViewModel / State → Repository → Service** とするが、一括導入しない。外部通信はUIから直接行わず、必要な場合に境界を設計する。Domain / UseCaseは複雑性が具体化してから検討する。

## Development Rules

- 作業前に`git status --short`と対象コードを読み、既存の未コミット変更を保護する。今回以前からある未追跡`.agents/`を削除・再インストールしない。
- 要件 → 仕様 → 計画 → 小さく実装 → テスト → レビュー → 検証 → 完了。受入条件を一つずつ満たす単位で進め、無関係な修正を混ぜない。
- 既存構成を優先し、不要な抽象化・Package・空の層を追加しない。改善提案には「現状 / 問題点 / 提案 / メリット / デメリット / 変更範囲」を記す。
- Package追加前に標準機能・既存依存で解けるか、保守状況・公式文書・対応SDK/Platform・導入影響を確認する。`pubspec.yaml`変更理由を記録し、必要時に`flutter pub get`でlockを更新、差分を確認する。一括upgradeしない。
- Flutter/Dart/Package固有の実装判断は実際のバージョンに合う公式文書で確認し、参照URLと適用判断を対象仕様または計画に残す。取得できない事項は「未確認」。推測で仕様を確定しない。
- バグは再現条件・実際の出力・原因を確認してから修正する。可能なら修正前に失敗する回帰テストを用意する。
- `*.g.dart`、`*.freezed.dart`、`.dart_tool/`、`build/`、`.metadata`などの生成・ツール管理ファイルを手動編集しない。現状build_runner / Freezed / json_serializableは未導入。必要な変更は入力元と正規ツールから行う。
- secretをコード・ログへ書かず、`.env`等をGitへコミットしない。現在`.gitignore`には`.env`専用ルールがないため、導入時に除外と追跡状態を確認する。Webクライアントに配布する設定を秘密の保管場所にしない。
- platform固有コード変更時は対応環境と影響範囲を確認する。
- **事前に理由・影響を説明しユーザーの許可が必要**: アーキテクチャ全面変更、状態管理/Navigationライブラリ変更、大規模依存追加、大規模リファクタリング、破壊的DB変更、migration削除、API contract変更、Android/iOS permission変更、Manifest/Info.plist重大変更、signing・production secret・production環境変更、secretのGitコミット、生成ファイル直接編集。通常はsecretコミット・生成物直接編集を避ける設計で解決する。

## Skill Usage

詳細手順は各Skillを読む。ここには利用場面だけを定義し、Skillを複製しない。

| 場面 | Skill |
|---|---|
| 対象ユーザー・目的・受入条件など要件が曖昧 | `interview-me` |
| 新機能・大きな変更の仕様化 | `spec-driven-development` |
| 仕様から実装計画・タスクを作る | `planning-and-task-breakdown` |
| 複数ファイルの実装、計画の次タスク | `incremental-implementation` |
| Flutter/Dart/Package仕様・導入判断の確認 | `source-driven-development` |
| 新しいロジック・振る舞いの実装 | `test-driven-development` |
| バグ・テスト失敗・予想外の動作 | `systematic-debugging` |
| 実装後・マージ前レビュー | `code-review-and-quality` |
| 完了・成功の報告前 | `verification-before-completion` |
| 長い仕様・設計・差分を図で理解する必要がある | `explain-visually` |

最初の5つは`.agents/skills/<name>/SKILL.md`、残りはユーザー共通Skill。Skill内の追加参照を、未導入Skillの自動インストール指示と解釈しない。

## Documents / Resume

- **要件**: `GOALS.md`（目的・制約・未確認事項）。**仕様**: 元資料`docs/アプリ仕様書.pptx`。現状は表題のみなので、機能着手時に`docs/spec-<feature>.md`で振る舞いと受入条件を定義する。今は空の仕様を増やさない。
- **計画と進捗の正本**: `PLANS.md`。大きなPhaseだけ`harness/build/phase-<id>-<name>.md`へ分離し、PLANSからリンクする。小さな修正はPLANS内のタスクと受入条件で足りる。
- ユーザー指定の保存先を優先し、Skillの既定`tasks/plan.md` / `tasks/todo.md`は重複作成しない。詳細計画を作る場合は Goal / Context / Scope / Out of Scope / Relevant Files / Dependencies / Implementation Steps / Tests / Acceptance Criteria / Risks / Unknowns を記載する。
- **実行証拠・引継ぎ**: `harness/build-log.md`。仕様本文やタスク一覧を再掲せず、変更・結果・残件・次の一手だけ更新する。
- 再開時はこのファイル → GOALS → PLANS → 最新ログ → 対象仕様・コードを読む。現在の差分と計画を照合し、未完了計画を別案件で上書きしない。
- 終了時はタスク状態とログを更新し、未実行検証・失敗・ユーザー判断待ちを明示する。承認済み範囲は繰り返し承認を求めない。今回のハーネス作成は製品仕様の承認ではない。

## Verification

コマンドはプロジェクトルートで実行する。初回・依存変更時は`flutter pub get`、環境確認は`flutter --version` / `dart --version`。SDKキャッシュの書込権限が必要な環境では、正式な権限承認を利用し、SDKやlockを手修正しない。

| 変更 | 必須の確認 |
|---|---|
| 文書のみ | 差分、リンク、現状との整合、`git diff --check`。アプリ検証を無条件に再実行しない |
| Small change（Dart） | `dart format --output=none --set-exit-if-changed lib test`、`flutter analyze`、関連テスト（現状`flutter test test/widget_test.dart`） |
| Feature | 上記format/analyze + `flutter test`、変更画面の操作確認 |
| Important flow | Feature + 該当するNavigation・保存/読込等のIntegration確認。未整備なら手動確認内容と自動化の残件を記録 |
| Dependency / Platform / Web起動設定 | Feature + 現在は`flutter build web --release`、影響Platformで動作確認 |
| Release | format、analyze、全テスト、導入済みIntegrationテスト、対象production build、主要フローの実機/ブラウザ確認 |

- 現在`integration_test/`も同SDK依存もない。`flutter test integration_test`を今の必須コマンドにしない。導入時に公式情報と対象デバイスに合う実行方法を確かめる（特にWebを同じコマンドで動くと仮定しない）。
- Android/iOS構成がないためAPK/App Bundle/iOSビルドは現在実行対象外。Platform追加が決まった時に必要なコマンドと環境を定義する。
- formatterはDart標準、lintは`package:flutter_lints/flutter.yaml`。analyzer除外は`build/**`と`web/**`、個別lint変更なし。初期調査では`dart format --output=none --set-exit-if-changed .`も確認する。通常は生成物を避け`lib test`を指定し、Dartソース配置追加時に対象を広げる。
- Unit: 導入したState/業務ロジック/Repository/Service。Widget: 画面と操作。Integration: 重要フロー。単純な文書変更や実装をなぞるだけのテストは増やさない。
- 完了条件は対象の受入条件、必要な検証、レビュー指摘の解決、進捗・ログ更新。実行できないものを成功扱いしない。build成功はブラウザ動作・公開成功を意味しない。

公式参照（2026-12-09確認）: [Flutter CLI](https://docs.flutter.dev/reference/flutter-cli)、[dart format](https://dart.dev/tools/dart-format)、[Web build](https://docs.flutter.dev/deployment/web)。実測結果はログに記録する。
