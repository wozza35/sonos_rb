require "sonos_rb/device/zone_player"
require "sonos_rb/service"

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

  describe '#coordinator_udns' do
    let(:udns) { %w[uuid:RINCON_1 uuid:RINCON_2] }
    let(:state) { instance_double(SonosRB::Service::ZoneGroupTopology::GetZoneGroupStateResponse, coordinator_udns: udns) }
    let(:topology) { instance_double(SonosRB::Service::ZoneGroupTopology, name: 'ZoneGroupTopology', get_zone_group_state: state) }
    let(:zone_player) { described_class.new(attributes, services: [topology]) }

    subject { zone_player.coordinator_udns }

    it { is_expected.to eq udns }
  end
end
