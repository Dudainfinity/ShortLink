class RedirectsController < ApplicationController
  # Resolve o código curto e redireciona para a URL original.
  def show
    link = Link.find_by(short_code: params[:short_code])
    return render_not_found if link.nil?

    link.register_click! # incremento atômico, não bloqueia o redirect

    # allow_other_host: o destino é, por definição, um domínio externo.
    # 302 (padrão) para que o contador registre cada acesso, em vez de o
    # navegador cachear um 301 e pular o servidor nas próximas visitas.
    redirect_to link.original_url, allow_other_host: true
  end

  private

  def render_not_found
    render "errors/not_found", status: :not_found
  end
end
