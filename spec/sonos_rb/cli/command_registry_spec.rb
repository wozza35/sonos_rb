require "sonos_rb/cli/command_registry"
require "sonos_rb/cli/session"
require "sonos_rb/device/zone_player"
require "sonos_rb/service"

describe SonosRB::CLI::CommandRegistry do
  describe ".commands_for" do
    let(:store) { instance_double(SonosRB::CLI::Session, selected_coordinator: coordinator) }

    subject { described_class.commands_for(store) }

    context 'when no coordinator is selected' do
      let(:coordinator) { nil }

      it 'offers the top-level commands' do
        expect(subject.map(&:command_name)).to eq %w[scan select help exit]
      end
    end

    context 'when a coordinator is selected' do
      let(:coordinator) { instance_double(SonosRB::Device::ZonePlayer, all_services: services) }

      context 'and it has a service with a matching command' do
        let(:rendering_control) { instance_double(SonosRB::Service::RenderingControl, name: 'RenderingControl') }
        let(:topology) { instance_double(SonosRB::Service::ZoneGroupTopology, name: 'ZoneGroupTopology') }
        let(:services) { [topology, rendering_control] }

        it 'offers the matching device commands plus deselect' do
          expect(subject.map(&:command_name)).to eq %w[volume deselect help exit]
        end

        it 'hands the volume command its service' do
          volume = subject.find { |cmd| cmd.command_name == "volume" }
          expect(volume).to be_a(SonosRB::CLI::Commands::Volume)
        end
      end

      context 'and it has no service with a matching command' do
        let(:topology) { instance_double(SonosRB::Service::ZoneGroupTopology, name: 'ZoneGroupTopology') }
        let(:services) { [topology] }

        it 'offers only deselect alongside the global commands' do
          expect(subject.map(&:command_name)).to eq %w[deselect help exit]
        end
      end
    end
  end
end
