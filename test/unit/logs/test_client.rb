# frozen_string_literal: true

require "test_helper"
require "minitest/autorun"
describe Auth0::Logs::Client do
  it "sends checkpoint pagination parameters" do
    requests = []
    response = Struct.new(:code, :body).new("200", '{"logs":[]}')
    client = Object.new
    client.define_singleton_method(:send) do |request|
      requests << request
      response
    end

    logs = Auth0::Logs::Client.new(client:).list(from: "checkpoint-id", take: 25)
    logs.pages.next_page

    _(requests.first.query).must_equal("page" => 0, "per_page" => 50, "include_totals" => true,
                                       "from" => "checkpoint-id", "take" => 25)
  end

  it "preserves offset pagination when checkpoint parameters are omitted" do
    requests = []
    response = Struct.new(:code, :body).new("200", '{"logs":[]}')
    client = Object.new
    client.define_singleton_method(:send) do |request|
      requests << request
      response
    end

    Auth0::Logs::Client.new(client:).list.pages.next_page

    _(requests.first.query).must_equal("page" => 0, "per_page" => 50, "include_totals" => true)
  end
end
