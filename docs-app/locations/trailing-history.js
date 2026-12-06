import HistoryLocation from '@ember/routing/history-location';

// History location whose URLs end in a slash, the form the prerendered pages are served at (/ember/docs/button/).
export default class TrailingHistoryLocation extends HistoryLocation {
  formatURL(url) {
    return super.formatURL(url.replace(/^([^?#]*[^/?#])(?=[?#]|$)/, '$1/'));
  }
}
