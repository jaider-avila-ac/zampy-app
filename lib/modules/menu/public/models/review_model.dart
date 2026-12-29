class ReviewModel {
  final String id;
  final String autorNombre;
  final String? autorAvatar;
  final String texto;
  final String? tiempoRelativo;
  final bool esPropia;

  /// La escribió alguien que esta persona bloqueó: llega sin su nombre ni su texto.
  final bool bloqueada;

  const ReviewModel({
    required this.id,
    required this.autorNombre,
    required this.texto,
    this.autorAvatar,
    this.tiempoRelativo,
    this.esPropia = false,
    this.bloqueada = false,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
    id: json['codigo'] as String,
    autorNombre:
        json['autorNombre'] as String? ?? json['autor'] as String? ?? 'Anónimo',
    autorAvatar: json['autorAvatar'] as String?,
    texto: json['texto'] as String? ?? '',
    tiempoRelativo: json['tiempoRelativo'] as String?,
    esPropia: json['esPropia'] as bool? ?? false,
    bloqueada: json['bloqueada'] as bool? ?? false,
  );
}
