# Codifica/decodifica inteiros em Base62 (0-9, a-z, A-Z).
#
# Usado para transformar o id sequencial de um Link em um código curto e único.
# Como cada id é único, o código gerado também é — sem necessidade de sorteio
# aleatório nem verificação de colisão no banco. A operação é O(log62 n):
# o id 1 vira "1", o id 1.000.000 vira apenas "4c92" (4 caracteres).
module Base62
  ALPHABET = ("0".."9").to_a + ("a".."z").to_a + ("A".."Z").to_a
  BASE = ALPHABET.size # 62

  module_function

  def encode(number)
    raise ArgumentError, "número deve ser >= 0" if number.negative?
    return ALPHABET[0] if number.zero?

    result = +""
    while number.positive?
      number, remainder = number.divmod(BASE)
      result.prepend(ALPHABET[remainder])
    end
    result
  end

  def decode(string)
    string.chars.reduce(0) do |acc, char|
      index = ALPHABET.index(char) or raise ArgumentError, "caractere inválido: #{char}"
      acc * BASE + index
    end
  end
end
