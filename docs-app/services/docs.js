import Service from '@ember/service';
import data from '../generated/components.json';

const byName = new Map(data.components.map((entry) => [entry.name, entry]));

// Generated doc block data for tables, search and the sidebar.
export default class DocsService extends Service {
  list = data.components;

  component(name) {
    return byName.get(name);
  }
}
