/// Taxonomía controlada para la clasificación de señaléticas viales.
enum TipoSenaletica {
  reglamentaria('Reglamentaria'),
  preventiva('Preventiva'),
  informativa('Informativa'),
  transitoria('Transitoria'),
  otra('Otra');

  const TipoSenaletica(this.label);

  final String label;

  static TipoSenaletica fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    for (final value in TipoSenaletica.values) {
      if (value.label.toLowerCase() == normalized) {
        return value;
      }
    }
    return TipoSenaletica.otra;
  }
}
