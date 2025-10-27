class Serie {
  final int volle;
  final int abraeumen;

  const Serie({required this.volle, required this.abraeumen});

  int get gesamt => volle + abraeumen;
}
