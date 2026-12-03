defmodule Cloak.Tags.DecoderTest do
  import Cloak.Tags.Decoder
  use ExUnit.Case, async: true

  doctest Cloak.Tags.Decoder

  describe "Cloak.Tags.Encoder/1" do
    test "it returns a key_tag and remainder as a map" do
      assert decode(<<1, 4, 25, 13, 33, 41, 1, 2>>) == %{
               tag: <<25, 13, 33, 41>>,
               remainder: <<1, 2>>
             }
    end

    test "it can decode tags of arbitrary length" do
      tag = 1..4934 |> Enum.to_list() |> Enum.map(fn num -> <<num>> end) |> Enum.join()

      assert decode(<<1, 130, 19, 70>> <> tag <> <<20, 30, 12>>) == %{
               tag: tag,
               remainder: <<20, 30, 12>>
             }
    end

    test "it reads only the length bytes of a large message" do
      remainder = :crypto.strong_rand_bytes(4_000_000)
      parent = self()

      spawn(fn ->
        result = decode(<<1, 4, 25, 13, 33, 41>> <> remainder)
        {:memory, bytes} = Process.info(self(), :memory)
        send(parent, {:decoded, result, bytes})
      end)

      assert_receive {:decoded, %{tag: <<25, 13, 33, 41>>, remainder: ^remainder}, bytes}, 5_000
      # A list of the whole message would take approx. 64 MB.
      assert bytes < 1_000_000
    end
  end
end
