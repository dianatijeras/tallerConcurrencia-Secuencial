defmodule Tpl do
  defstruct [:id, :nombre, :vars]

  def render(%Tpl{id: id, vars: vars}) do
    base = "Hola {{nombre}}, tu pedido {{pedido}} está {{estado}}."

    html =
      Enum.reduce(vars, base, fn {k, v}, acc ->
        String.replace(acc, "{{#{k}}}", v)
      end)

    # Simula costo según tamaño
    :timer.sleep(div(String.length(html), 5))
    {id, html}
  end
end
