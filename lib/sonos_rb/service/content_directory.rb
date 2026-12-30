require_relative 'base'
require_relative 'content_directory/browse_response'

module SonosRB
  module Service
    class ContentDirectory < Base
      QUEUE = 'Q:0'

      def browse_queue(limit:)
        response = call(
          'Browse',
          ObjectID: QUEUE,
          BrowseFlag: 'BrowseDirectChildren',
          Filter: '*',
          StartingIndex: 0,
          RequestedCount: limit,
          SortCriteria: ''
        )
        BrowseResponse.new(response)
      end
    end
  end
end
