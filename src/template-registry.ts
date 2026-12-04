// Lets apps that do not use strict-mode templates yet consume the Glint types:
// import this registry into the app's own.
// See https://typed-ember.gitbook.io/glint/environments/ember/authoring-addons

import type FileDropZone from './components/file-drop-zone.gts';

export default interface Registry {
  FileDropZone: typeof FileDropZone;
}
