const POLL_INTERVAL = 2000;
const PAGE_SIZE = 200;
const MAX_TRACKS = 200; // the most the server queues in one request
const collator = new Intl.Collator(undefined, { numeric: true, sensitivity: 'base' });

function sortBy(items, ...keys) {
  return [...items].sort((a, b) => {
    for (const key of keys) {
      const order = collator.compare(a[key], b[key]);
      if (order) return order;
    }
    return 0;
  });
}

async function api(path, body) {
  const options = body === undefined ? {} : {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  };
  let response;
  try {
    response = await fetch('/api' + path, options);
  } catch {
    throw new Error("Can't reach the SonosRB server. Is it still running?");
  }
  const text = await response.text();
  let data = null;
  try { data = JSON.parse(text); } catch { /* not every response has a body */ }
  if (!response.ok) throw new Error(data?.error || 'Something went wrong on the server.');
  return data;
}

document.addEventListener('alpine:init', () => {
  Alpine.data('sonos', () => ({
    tracks: [], albums: [], directory: '', scanning: false, loaded: false,
    speakers: [], speakerId: '', findingSpeakers: false,
    port: location.port || 80,
    view: localStorage.getItem('view') || 'albums',
    sort: localStorage.getItem('sort') || 'title',
    albumSort: localStorage.getItem('albumSort') || 'name',
    detail: null, search: '', rows: [], shown: PAGE_SIZE,
    queue: { total: 0, items: [] },
    artists: new Set(), durations: new Map(),
    now: null, position: 0, volume: 0, seeking: false, adjusting: false,
    desktopAudio: false,
    error: '', message: '',

    init() {
      for (const setting of ['view', 'sort', 'albumSort']) {
        this.$watch(setting, value => localStorage.setItem(setting, value));
      }
      // Sorting a big library is slow, so do it only when something changes.
      Alpine.effect(() => {
        this.rows = this.buildRows();
        this.shown = PAGE_SIZE;
      });
      this.loadLibrary();
      this.loadSpeakers();
      this.attempt(async () => { this.desktopAudio = (await api('/features')).desktop_audio; });
      setInterval(() => { if (!document.hidden) this.refresh(); }, POLL_INTERVAL);
      setInterval(() => {
        if (this.playing && !this.seeking && this.position < (this.now.duration || 0)) this.position++;
      }, 1000);
    },

    get playing() {
      return ['PLAYING', 'TRANSITIONING'].includes(this.now?.state);
    },

    get searching() {
      return this.search.trim() !== '';
    },

    get page() {
      return this.searching || this.detail ? 'list' : { albums: 'albums', queue: 'queue' }[this.view] || 'list';
    },

    // An album keeps its own running order.
    get sortable() {
      return this.searching || this.detail?.type !== 'album';
    },

    get heading() {
      if (this.searching) return 'Search results';
      if (!this.detail) return 'Songs';
      if (this.detail.type === 'artist') return this.detail.key;
      return this.albums.find(({ key }) => key === this.detail.key)?.name || '';
    },

    get sortedAlbums() {
      return this.albumSort === 'artist' ? sortBy(this.albums, 'artist', 'name') : sortBy(this.albums, 'name');
    },

    // Frozen so that Alpine doesn't track every song individually.
    buildRows() {
      if (this.page !== 'list') return Object.freeze([]);
      if (!this.sortable) return this.albums.find(({ key }) => key === this.detail.key)?.tracks || Object.freeze([]);

      let tracks = this.tracks;
      if (this.searching) {
        const words = this.search.toLowerCase().split(/\s+/).filter(Boolean);
        tracks = tracks.filter(({ title, artist, album, filename }) => {
          const text = `${title} ${artist} ${album} ${filename}`.toLowerCase();
          return words.every(word => text.includes(word));
        });
      } else if (this.detail) {
        const artist = this.detail.key.toLowerCase();
        tracks = tracks.filter(track => track.artist.toLowerCase() === artist);
      }
      // The server sends the library in album order.
      if (this.sort === 'album') return Object.freeze([...tracks]);
      return Object.freeze(this.sort === 'artist' ? sortBy(tracks, 'artist', 'album', 'disc', 'number') : sortBy(tracks, this.sort));
    },

    show(view) {
      this.view = view;
      this.detail = null;
      this.search = '';
      if (view === 'queue') this.loadQueue();
      window.scrollTo(0, 0);
    },

    open(type, key) {
      this.detail = { type, key };
      this.search = '';
      window.scrollTo(0, 0);
    },

    isArtist(name) {
      return this.artists.has(name?.toLowerCase());
    },

    isAlbum(name) {
      return this.albums.some(({ key }) => key === name?.toLowerCase());
    },

    isPlayingFromQueue(item, index) {
      return this.now?.queue_position === index + 1 && item.track_id === this.now.track_id && item.title === this.now.title;
    },

    async attempt(action) {
      try {
        await action();
        this.error = '';
        return true;
      } catch (error) {
        this.error = error.message;
        return false;
      }
    },

    async loadLibrary() {
      await this.attempt(async () => {
        const library = await api('/library');
        this.directory = library.directory;
        this.scanning = library.scanning;
        this.loaded = true;
        if (!library.scanning || !this.tracks.length) {
          const tracks = Object.freeze(library.tracks.map(Object.freeze));
          this.artists = new Set(tracks.map(({ artist }) => artist.toLowerCase()));
          this.durations = new Map(tracks.map(({ id, duration }) => [id, duration]));
          this.albums = this.groupAlbums(tracks);
          this.tracks = tracks;
        }
        if (library.scanning) setTimeout(() => this.loadLibrary(), 1000);
      });
    },

    async rescanLibrary() {
      this.scanning = true;
      if (await this.attempt(() => api('/library/scan', {}))) this.loadLibrary();
      else this.scanning = false;
    },

    groupAlbums(tracks) {
      const albums = new Map();
      for (const track of tracks) {
        const key = track.album.toLowerCase();
        if (!albums.has(key)) albums.set(key, { key, name: track.album, artist: track.artist, tracks: [] });
        const album = albums.get(key);
        if (album.artist !== track.artist) album.artist = 'Various artists';
        album.tracks.push(track);
      }
      for (const album of albums.values()) Object.freeze(album.tracks);
      return Object.freeze([...albums.values()].map(Object.freeze));
    },

    async loadSpeakers(rescan = false) {
      this.findingSpeakers = true;
      await this.attempt(async () => {
        this.speakers = rescan ? await api('/speakers/scan', {}) : await api('/speakers');
        const wanted = this.speakerId || localStorage.getItem('speaker');
        const speaker = this.speakers.find(({ id }) => id === wanted) || this.speakers[0];
        this.speakerId = speaker?.id || '';
        this.refresh();
        if (this.view === 'queue') this.loadQueue();
      });
      this.findingSpeakers = false;
    },

    speakerChanged() {
      localStorage.setItem('speaker', this.speakerId);
      this.now = null;
      this.queue = { total: 0, items: [] };
      this.refresh();
      if (this.view === 'queue') this.loadQueue();
    },

    async loadQueue() {
      const id = this.speakerId;
      if (!id) return;
      await this.attempt(async () => {
        const queue = await api(`/speakers/${id}/queue`);
        if (id === this.speakerId) this.queue = Object.freeze(queue);
      });
    },

    async refresh() {
      const id = this.speakerId;
      if (!id || this.refreshing) return;
      this.refreshing = true;
      try {
        const status = await api(`/speakers/${id}/status`);
        if (id !== this.speakerId) return;
        this.now = status;
        if (!this.seeking) this.position = status.position || 0;
        if (!this.adjusting) this.volume = status.volume;
        if (this.pollFailed) this.error = '';
        this.pollFailed = false;
      } catch (error) {
        this.pollFailed = true;
        this.error = error.message;
      } finally {
        this.refreshing = false;
      }
    },

    async command(name, body = {}) {
      const succeeded = await this.attempt(() => api(`/speakers/${this.speakerId}/${name}`, body));
      if (succeeded) await this.refresh();
      if (succeeded && this.view === 'queue' && name !== 'volume' && name !== 'seek') await this.loadQueue();
      return succeeded;
    },

    // Plays the chosen track, followed by the rest of the list.
    play(index) {
      return this.command('play', { track_ids: this.rows.slice(index, index + MAX_TRACKS).map(({ id }) => id) });
    },

    async enqueue(all) {
      const tracks = all.slice(0, MAX_TRACKS);
      if (!await this.command('queue', { track_ids: tracks.map(({ id }) => id) })) return;
      this.message = tracks.length === 1 ? `Added “${tracks[0].title}” to the queue` : `Added ${all.length > MAX_TRACKS ? 'the first ' : ''}${tracks.length} songs to the queue`;
      clearTimeout(this.messageTimer);
      this.messageTimer = setTimeout(() => { this.message = ''; }, 3000);
    },

    async seek(position) {
      await this.command('seek', { position });
      this.seeking = false;
    },

    async setVolume(volume) {
      await this.command('volume', { volume });
      this.adjusting = false;
    },

    time(seconds) {
      if (seconds == null) return '';
      const minutes = Math.floor(seconds / 60);
      return `${minutes}:${String(Math.floor(seconds % 60)).padStart(2, '0')}`;
    },
  }));
});
