defmodule Youvid.HttpClient do
  @moduledoc false

  alias HTTPoison.Error
  alias HTTPoison.Response

  @default_timeout 30_000

  @spec get(String.t()) :: {:ok, any} | {:error, any}
  def get(url) do
    timeout = Application.get_env(:youvid, :http_timeout, @default_timeout)
    HTTPoison.get(url, [], timeout: timeout)
    |> handle_response()
  end

  # Success
  defp handle_response({:ok, %Response{status_code: 200, body: body}}),
    do: {:ok, body}

  # Client errors
  defp handle_response({:ok, %Response{status_code: 400}}),
    do: {:error, :bad_request}

  defp handle_response({:ok, %Response{status_code: 401}}),
    do: {:error, :unauthorized}

  defp handle_response({:ok, %Response{status_code: 403}}),
    do: {:error, :forbidden}

  defp handle_response({:ok, %Response{status_code: 404}}),
    do: {:error, :not_found}

  defp handle_response({:ok, %Response{status_code: 429}}),
    do: {:error, :rate_limit_exceeded}

  # Server errors
  defp handle_response({:ok, %Response{status_code: code}}) when code >= 500,
    do: {:error, :server_error}

  # Network/connection errors
  defp handle_response({:error, %Error{reason: reason}}), do: {:error, reason}

  # Catch-all for unexpected responses
  defp handle_response(response), do: {:error, {:unexpected_response, response}}
end
