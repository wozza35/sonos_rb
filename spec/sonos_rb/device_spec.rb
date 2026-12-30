require "sonos_rb/device"

describe SonosRB::Device do
  describe '.build' do
    let(:attributes) { {deviceType: "urn:schemas-upnp-org:device:#{device_name}:1"} }

    subject { described_class.build(attributes) }

    context 'when a subclass exists' do
      let(:device_name) { 'ZonePlayer' }

      it 'creates and returns an instance of the subclass' do
        device = double
        expect(SonosRB::Device::ZonePlayer).to receive(:new).with(attributes, services: [], embedded_devices: []).and_return device
        expect(subject).to be device
      end
    end

    context 'when no subclass exists' do
      let(:device_name) { 'MediaServer' }

      it 'creates and returns an instance of the Base device' do
        device = double
        expect(SonosRB::Device::Base).to receive(:new).with(attributes, services: [], embedded_devices: []).and_return device
        expect(subject).to be device
      end
    end
  end
end
