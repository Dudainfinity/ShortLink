require "test_helper"

class ShorteningFlowTest < ActionDispatch::IntegrationTest
  test "cria um link curto pelo formulário" do
    assert_difference("Link.count", 1) do
      post links_path, params: { link: { original_url: "exemplo.com/produto" } }
    end
    assert_redirected_to root_path
    assert_equal "https://exemplo.com/produto", Link.last.original_url
  end

  test "não cria link com url inválida e re-renderiza o formulário" do
    assert_no_difference("Link.count") do
      post links_path, params: { link: { original_url: "url invalida" } }
    end
    assert_response :unprocessable_content
  end

  test "redireciona pelo código curto e conta o clique" do
    link = Link.create!(original_url: "https://exemplo.com")

    get short_path(link.short_code)
    assert_redirected_to "https://exemplo.com"
    assert_equal 1, link.reload.clicks_count

    get short_path(link.short_code)
    assert_equal 2, link.reload.clicks_count
  end

  test "código curto inexistente retorna 404" do
    get short_path("naoexiste")
    assert_response :not_found
  end
end
