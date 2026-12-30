const POLL_INTERVAL = 2000;
const MAX_RESULTS = 200;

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
    search: '', album: null,
    now: null, position: 0, volume: 0, seeking: false, adjusting: false,
    desktopAudio: false,
    error: '', message: '',

    init() {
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

    get matches() {
      const words = this.search.toLowerCase().split(/\s+/).filter(Boolean);
      return this.tracks.filter(({ title, artist, album }) => {
        const text = `${title} ${artist} ${album}`.toLowerCase();
        return words.every(word => text.includes(word));
      });
    },

    get visibleTracks() {
      return this.search.trim() ? this.matches.slice(0, MAX_RESULTS) : (this.album?.tracks || []);
    },

    get resultCount() {
      const count = this.matches.length;
      if (count > MAX_RESULTS) return `Showing the first ${MAX_RESULTS} of ${count} songs`;
      return count === 1 ? '1 song' : `${count} songs`;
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
          this.tracks = library.tracks;
          this.albums = this.groupAlbums(library.tracks);
          if (this.album) this.album = this.albums.find(({ key }) => key === this.album.key) || null;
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
      return [...albums.values()];
    },

    openAlbum(album) {
      this.album = album;
      window.scrollTo(0, 0);
    },

    async loadSpeakers(rescan = false) {
      this.findingSpeakers = true;
      await this.attempt(async () => {
        this.speakers = rescan ? await api('/speakers/scan', {}) : await api('/speakers');
        const wanted = this.speakerId || localStorage.getItem('speaker');
        const speaker = this.speakers.find(({ id }) => id === wanted) || this.speakers[0];
        this.speakerId = speaker?.id || '';
        this.refresh();
      });
      this.findingSpeakers = false;
    },

    speakerChanged() {
      localStorage.setItem('speaker', this.speakerId);
      this.now = null;
      this.refresh();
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
      return succeeded;
    },

    // Plays the chosen track, followed by the rest of the list.
    play(index) {
      return this.command('play', { track_ids: this.visibleTracks.slice(index).map(({ id }) => id) });
    },

    async enqueue(tracks) {
      if (!await this.command('queue', { track_ids: tracks.map(({ id }) => id) })) return;
      this.message = tracks.length === 1 ? `Added “${tracks[0].title}” to the queue` : `Added ${tracks.length} songs to the queue`;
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
