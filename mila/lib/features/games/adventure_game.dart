class AdventureGame {
  const AdventureGame(
    this.title,
    this.description,
    this.image, {
    this.introDialogueId,
    this.id,
  });
  final String title;
  final String description;
  final String image;
  final String? introDialogueId;
  final String? id;

  String get art => 'assets/mila/iconos/$image';
}
