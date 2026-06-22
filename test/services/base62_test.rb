require "test_helper"

class Base62Test < ActiveSupport::TestCase
  test "codifica zero como o primeiro caractere do alfabeto" do
    assert_equal "0", Base62.encode(0)
  end

  test "codifica 61 como Z (último caractere)" do
    assert_equal "Z", Base62.encode(61)
  end

  test "codifica 62 como 10 (carrega para a próxima casa)" do
    assert_equal "10", Base62.encode(62)
  end

  test "encode e decode são inversos" do
    [0, 1, 61, 62, 12_345, 238_328, 9_999_999].each do |n|
      assert_equal n, Base62.decode(Base62.encode(n))
    end
  end

  test "rejeita número negativo" do
    assert_raises(ArgumentError) { Base62.encode(-1) }
  end

  test "rejeita caractere inválido na decodificação" do
    assert_raises(ArgumentError) { Base62.decode("ab!") }
  end
end
