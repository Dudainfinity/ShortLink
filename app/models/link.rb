class Link < ApplicationRecord
  # Deslocamento aplicado ao id antes de codificar em Base62.
  # Garante que todo código tenha no mínimo 4 caracteres (62**3 = 238_328),
  # evitando códigos triviais como "1" ou "2" para os primeiros registros.
  SHORT_CODE_OFFSET = 62**3

  validates :original_url, presence: true
  validate  :original_url_must_be_valid_http

  before_validation :normalize_url

  # O código curto deriva do id (único e auto-incremental), então é único por
  # construção — sem sorteio aleatório nem verificação de colisão no banco.
  after_create :assign_short_code

  # Incremento atômico no banco (UPDATE ... SET clicks_count = clicks_count + 1).
  # Evita race condition de leitura-modificação-escrita sob acessos concorrentes.
  def register_click!
    self.class.update_counters(id, clicks_count: 1)
  end

  def short_code_for(id_value = id)
    Base62.encode(id_value + SHORT_CODE_OFFSET)
  end

  private

  def assign_short_code
    update_column(:short_code, short_code_for)
  end

  def normalize_url
    return if original_url.blank?

    self.original_url = original_url.strip
    unless original_url.match?(%r{\Ahttps?://}i)
      self.original_url = "https://#{original_url}"
    end
  end

  def original_url_must_be_valid_http
    return if original_url.blank?

    uri = URI.parse(original_url)
    valid = uri.is_a?(URI::HTTP) && uri.host.present? && uri.host.include?(".")
    errors.add(:original_url, "não é uma URL válida") unless valid
  rescue URI::InvalidURIError
    errors.add(:original_url, "não é uma URL válida")
  end
end
