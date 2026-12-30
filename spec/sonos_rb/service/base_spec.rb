require "sonos_rb/service/base"

describe SonosRB::Service::Base do
  let(:base_uri) { URI('http://192.168.0.182:1400') }
  let(:attributes) do
    {
      serviceType: 'urn:schemas-upnp-org:service:AVTransport:1',
      controlURL: '/MediaRenderer/AVTransport/Control',
    }
  end
  let(:service) { described_class.new(attributes:, base_uri:) }

  describe '#name' do
    subject { service.name }
    it { is_expected.to eq 'AVTransport' }
  end

  describe '#host' do
    subject { service.host }
    it { is_expected.to eq '192.168.0.182' }
  end

  describe '#call' do
    let(:action) { 'GetTransportInfo' }
    let(:response) { instance_double(Net::HTTPResponse, body: '<xml/>') }
    let(:soap_request) { instance_double(SonosRB::SOAP::Request, perform: response) }
    let(:arguments) { {} }

    before do
      allow(SonosRB::SOAP::Request).to receive(:new)
        .with(URI('http://192.168.0.182:1400/MediaRenderer/AVTransport/Control'), action, attributes[:serviceType], arguments)
        .and_return(soap_request)
    end

    subject { service.call(action) }

    it 'performs a SOAP request and returns the XML document' do
      expect(subject).to be_a(REXML::Document)
      expect(subject.to_s).to eq('<xml/>')
    end

    context 'when the device responds with a fault' do
      let(:response) do
        instance_double(Net::HTTPResponse, body: <<~XML)
          <s:Envelope xmlns:s="http://schemas.xmlsoap.org/soap/envelope/"><s:Body><s:Fault>
            <detail><UPnPError xmlns="urn:schemas-upnp-org:control-1-0"><errorCode>701</errorCode></UPnPError></detail>
          </s:Fault></s:Body></s:Envelope>
        XML
      end

      it 'raises an error containing the UPnP error code' do
        expect { subject }.to raise_error(SonosRB::Service::Error, /GetTransportInfo failed .*701/)
      end
    end

    context 'when arguments are provided' do
      let(:arguments) { {Foo: 'Bar'} }

      subject { service.call(action, arguments) }

      it 'performs a SOAP request and returns the XML document' do
        expect(subject).to be_a(REXML::Document)
        expect(subject.to_s).to eq('<xml/>')
      end
    end
  end
end
