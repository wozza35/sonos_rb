require "sonos_rb/device/zone_player"

describe SonosRB::Device::ZonePlayer do
  let(:attributes) do
    {
      deviceType: 'urn:schemas-upnp-org:device:ZonePlayer:1',
      roomName: 'Bedroom',
      displayName: 'Arc'
    }
  end
  let(:zone_player) { described_class.new(attributes) }

  it 'is a Device::Base' do
    expect(zone_player).to be_a(SonosRB::Device::Base)
  end

  describe '#room_name' do
    subject { zone_player.room_name }
    it { is_expected.to eq 'Bedroom' }
  end

  describe '#display_name' do
    subject { zone_player.display_name }
    it { is_expected.to eq 'Arc' }
  end
end
