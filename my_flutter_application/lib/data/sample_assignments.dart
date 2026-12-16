import '../models/assignment.dart';

List<Assignment> sampleAssignments(DateTime now) => [
  Assignment(
    subject: '情報リテラシー',
    title: '第3回 レポート',
    dueAt: now.subtract(const Duration(days: 1)),
    description: '授業で学んだ情報セキュリティの事例を調べ、対策について800字程度でまとめてください。',
    submission: '学習支援システムにPDFをアップロード',
    memo: '参考文献と学籍番号を忘れずに記載する。',
  ),
  Assignment(
    subject: 'プログラミング演習',
    title: '画面遷移の実装',
    dueAt: now.add(const Duration(days: 1)),
    description: 'Flutterで2つの画面を作成し、一覧から詳細へ移動できるようにしてください。',
    submission: 'ソースコードと動作画面の画像を提出',
    memo: '戻る操作と日本語の表示を確認する。',
  ),
  Assignment(
    subject: '数学',
    title: '演習問題 第5章',
    dueAt: now.add(const Duration(days: 6)),
    description: '教科書の第5章、問1から問8までを解いてください。途中式も記載します。',
    submission: '次回の授業でノートを提出',
    memo: '問6は授業の例題を見直す。',
  ),
  Assignment(
    subject: '英語コミュニケーション',
    title: '英作文の提出',
    dueAt: now.subtract(const Duration(days: 2)),
    description: '好きな場所について、英語で150語程度の文章を書いてください。',
    submission: '学習支援システムの入力欄から提出',
    memo: '提出済み。先生からのコメントを後日確認する。',
    isCompleted: true,
  ),
];
