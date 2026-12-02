# frozen_string_literal: true

require "net/http"
require "openssl"
require "uri"

module AdminProxy
  # Sends a request to the Function URL and returns what came back.
  class Transport
    class Error < StandardError
    end

    # The headers are those of Net::HTTP, name => array of values, names in lower case.
    Response = Data.define(:status, :headers, :body)

    # A little over the 30 seconds the function may run.
    def initialize(read_timeout: 35)
      @read_timeout = read_timeout
    end

    def call(method:, url:, headers:, body:)
      request = Net::HTTPGenericRequest.new(method, !body.empty?, true, url.request_uri, headers)
      request.body = body unless body.empty?
      response = Net::HTTP.start(url.host, url.port, use_ssl: true, read_timeout: @read_timeout) {|http| http.request(request) }
      Response[status: Integer(response.code, 10), headers: response.to_hash, body: response.body.to_s]
    rescue SocketError, SystemCallError, IOError, Timeout::Error, OpenSSL::SSL::SSLError, Net::ProtocolError => e
      raise Error, "#{e.class}: #{e.message}"
    end
  end
end
