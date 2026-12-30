require 'rexml/document'
require "sonos_rb/service/rendering_control/get_volume_response"

describe SonosRB::Service::RenderingControl::GetVolumeResponse do
  let(:xml) do
    <<~XML
      <?xml version="1.0" encoding="utf-8"?>
      <s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/" s:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/">
        <s:Body>
          <u:GetVolumeResponse xmlns:u="urn:schemas-upnp-org:service:RenderingControl:1">
            <CurrentVolume>37</CurrentVolume>
          </u:GetVolumeResponse>
        </s:Body>
      </s:Envelope>
    XML
  end
  let(:response) { REXML::Document.new(xml) }
  let(:unit) { described_class.new(response) }

  describe '#current_volume' do
    subject { unit.current_volume }

    it { is_expected.to eq 37 }
  end
end
