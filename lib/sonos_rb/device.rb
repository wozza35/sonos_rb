module SonosRB
  module Device
    autoload :Base, File.expand_path('device/base', __dir__)
    autoload :ZonePlayer, File.expand_path('device/zone_player', __dir__)

    def self.build(attributes, services: [], embedded_devices: [])
      class_name = attributes[:deviceType].split(':')[-2]
      klass = const_defined?(class_name, false) ? const_get(class_name) : Base
      klass.new(attributes, services: services, embedded_devices: embedded_devices)
    end
  end
end
