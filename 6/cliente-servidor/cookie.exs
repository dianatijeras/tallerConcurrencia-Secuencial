defmodule Cookie do
alias DialyxirVendored.Formatter.IgnoreFile

  @longitud_llave

  def main() do
    :crypto.strong_rand_bytes(@longitud_llave)
    |> Base.encode64()
    |> IO.puts()
  end
end

Cookie.main()
