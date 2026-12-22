# Reads the requests with Ruby's OpenSSL bindings, so the library's own code is not checking itself.
# Checks the signature, then compares each text field byte for byte with what was sent.
require "json"
require "openssl"

FIELDS = { "2.5.4.4" => "serial", "2.5.4.26" => "location", "2.5.4.15" => "industry" }.freeze

def fields(request)
  extensions = request.attributes.find { |attribute| attribute.oid == "extReq" }.value.value.first.value
  alt_name = extensions.find { |extension| extension.value.first.oid == "2.5.29.17" }
  directory_name = OpenSSL::ASN1.decode(alt_name.value.last.value).value.first.value.first
  directory_name.value.to_h do |set|
    type, text = set.value.first.value
    [FIELDS[type.oid], text.value.dup.force_encoding("UTF-8")]
  end
end

rows = STDIN.each_line.map { |line| JSON.parse(line) }
puts "template,text,signature,serial,location,industry"
rows.each do |row|
  request = OpenSSL::X509::Request.new(row["pem"])
  row["read"] = fields(request)
  same = %w[serial location industry].map { |name| row["read"][name] == row["sent"][name] ? "same" : "changed" }
  puts [row["template"], row["kind"], request.verify(request.public_key) ? "valid" : "invalid", *same].join(",")
end

example = rows.find { |row| row["kind"] != "English" }
sent, read = example["sent"]["industry"], example["read"]["industry"]
puts "", "sent: [#{sent}] #{sent.bytesize} bytes", "read: [#{read.gsub(/[[:cntrl:]]/, "·")}] #{read.bytesize} bytes"
