require "test_helper"

class LinkTest < ActiveSupport::TestCase
  test "exige original_url" do
    link = Link.new(original_url: "")
    assert_not link.valid?
    assert_not_empty link.errors[:original_url]
  end

  test "rejeita url sem domínio válido" do
    link = Link.new(original_url: "isso nao e url")
    assert_not link.valid?
  end

  test "normaliza url adicionando https quando falta o esquema" do
    link = Link.create!(original_url: "exemplo.com/pagina")
    assert_equal "https://exemplo.com/pagina", link.original_url
  end

  test "preserva o esquema http existente" do
    link = Link.create!(original_url: "http://exemplo.com")
    assert_equal "http://exemplo.com", link.original_url
  end

  test "gera short_code após criação com no mínimo 4 caracteres" do
    link = Link.create!(original_url: "https://exemplo.com")
    assert link.short_code.present?
    assert_operator link.short_code.length, :>=, 4
  end

  test "short_codes são únicos entre links diferentes" do
    a = Link.create!(original_url: "https://a.com")
    b = Link.create!(original_url: "https://b.com")
    assert_not_equal a.short_code, b.short_code
  end

  test "register_click incrementa o contador atomicamente" do
    link = Link.create!(original_url: "https://exemplo.com")
    assert_equal 0, link.clicks_count
    3.times { link.register_click! }
    assert_equal 3, link.reload.clicks_count
  end
end
