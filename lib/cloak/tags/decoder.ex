defmodule Cloak.Tags.Decoder do
  # A decoder that will let us read tags specified in the Format specified by
  # the `Cloak.Tags.Encoder`
  #
  # This scheme follows a Type, Length, Value triplet and is based on DER
  # encoding for certificates https://en.wikipedia.org/wiki/X.690#DER_encoding
  #
  # It returns a map containing the tag and the remainder of the binary
  # which we can use to decode the ciphertext.

  # Exclude this module from public documentation as it should only be used
  # internally by Cloak
  @moduledoc false

  @offset 2
  @byte_length 256
  @half_byte 128

  def decode(message) do
    length = tag_length(message)

    case message do
      <<tlv::binary-size(length), remainder::binary>> ->
        %{tag: tag(tlv), remainder: remainder}

      _other ->
        :error
    end
  end

  defp tag_length(message) do
    <<_type::size(8), len::size(8), rest::binary>> = message

    tag_length(len, rest)
  end

  defp tag_length(num, rest) when num >= @half_byte do
    @offset + num - @half_byte + value_bytes(rest, num - @half_byte)
  end

  defp tag_length(num, _rest), do: @offset + num

  defp tag(<<_type::size(8), len::size(8), rest::binary>>) when len >= @half_byte do
    size = len - @half_byte
    <<_value_bytes::binary-size(size), tag::binary>> = rest

    tag
  end

  defp tag(<<_type::size(8), _len::size(8), tag::binary>>) do
    tag
  end

  # Reads only the length bytes: the rest of the message can be megabytes of ciphertext,
  # and a list of it would take 16 bytes of memory per byte.
  defp value_bytes(rest, num_bytes) do
    rest
    |> binary_part(0, min(num_bytes, byte_size(rest)))
    |> :binary.bin_to_list()
    |> Enum.reduce(0, fn value, acc -> acc * @byte_length + value end)
  end
end
