module SonosRB
  module Service
    autoload :AVTransport, File.expand_path('service/av_transport', __dir__)
    autoload :Base, File.expand_path('service/base', __dir__)
    autoload :ContentDirectory, File.expand_path('service/content_directory', __dir__)
    autoload :Error, File.expand_path('service/error', __dir__)
    autoload :ZoneGroupTopology, File.expand_path('service/zone_group_topology', __dir__)
    autoload :RenderingControl, File.expand_path('service/rendering_control', __dir__)

    def self.build(attributes:, base_uri:)
      class_name = attributes[:serviceType].split(':')[-2]
      klass = const_defined?(class_name, false) ? const_get(class_name) : Base
      klass.new(base_uri: base_uri, attributes:)
    end
  end
end
