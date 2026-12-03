ember-file-drop-zone
==============================================================================
[![Greenkeeper badge](https://badges.greenkeeper.io/st-h/ember-file-drop-zone.svg)](https://greenkeeper.io/)
[![Latest NPM release][npm-badge]][npm-badge-url]
[![TravisCI Build Status][travis-badge]][travis-badge-url]
[![Coverage Status](https://coveralls.io/repos/github/st-h/ember-file-drop-zone/badge.svg?branch=master)](https://coveralls.io/github/st-h/ember-file-drop-zone?branch=master)
[![Code Climate][codeclimate-badge]][codeclimate-badge-url]
[![Ember Observer Score][ember-observer-badge]][ember-observer-badge-url]
[![Dependencies][dependencies-badge]][dependencies-badge-url]
[![Dev Dependencies][devDependencies-badge]][devDependencies-badge-url]

easily add a dropzone to enable file drag and drop to your ember app


Compatibility
------------------------------------------------------------------------------

* Ember.js v3.16 or above
* Ember CLI v2.13 or above
* Node.js v10 or above

Since version 1.0.0 this addon makes use of glimmer components only.


Installation
------------------------------------------------------------------------------

```
ember install ember-file-drop-zone
```

Demo
------------------------------------------------------------------------------

check out the [demo page](https://st-h.github.io/ember-file-drop-zone/)


Usage
------------------------------------------------------------------------------

See the source code of the [demo app](tests/dummy/app/) for more complex examples

### Component
```
<FileDropZone @onDrop={{this.addFiles}} @disabled={{this.dropZoneDisabled}} as |state|>
  {{#if state.hovering}}
    hovering over the dropzone
  {{else if state.dragging}}
    dragging is active
  {{else}}
    drop your files here...
  {{/if}}
</FileDropZone>
```

### Filtering by file type
```
<FileDropZone
  @accept="image/*,.pdf"
  @onDrop={{this.addFiles}}
  @onDropRejected={{this.handleRejected}}
as |state|>
  drop images or PDFs here...
</FileDropZone>
```

### Parameters
|Paramter|type|default|description
|-|-|-|-|
|**disabled**| boolean | false | when set to true, the dropzone is disabled and files can no longer be dropped|
|**accept**| string | undefined | comma-separated list of accepted file types. Supports MIME types (`application/pdf`), extensions (`.pdf`), and wildcards (`image/*`). When set, only matching files are passed to `onDrop`; rejected files are passed to `onDropRejected`. When not set, all files are passed to `onDrop`.|

### Events

#### onDrop(files, entries)
called when files have been dropped (or when only accepted files remain after filtering via `@accept`)

**files** an array of js file objects that were dropped

**entries** an array of the `FileSystemEntry` of every dropped item (`webkitGetAsEntry()`), read during the drop event because they cannot be read later. A dropped folder arrives as one `FileSystemDirectoryEntry` whose files can be read from it. Not filtered by `@accept`. Empty where the browser offers no entries.

#### onDropRejected(files)
called when files have been dropped that do not match the `@accept` filter

**files** an array of js file objects that were rejected

#### onDragEnter()
called when files are being dragged over the dropzone

#### onDragLeave()
called when files are no longer dragged over the dropzone

Styling
------------------------------------------------------------------------------
This addon does not provide any predefined styles. However, it applies appropriate css class names so that look can be modified as needed.

|class|description|
|-|-|
|ember-file-drop-zone|Used to style the default state of the dropzone|
|disabled|Applied when the dropzone is disabled|
|dragging|Applied when one or more files are current being dragged over the dropzone|

Please see [app.css](tests/dummy/app/styles/app.css) for a styling example:

```
.ember-file-drop-zone {
  // initial styles
}

.ember-file-drop-zone.disabled {
  // styles when disabled
}

.ember-file-drop-zone.dragging:not(.disabled) {
  // styles when files are being dragged over the window, but not over the dropzone and dropzone is not disabled
}

.ember-file-drop-zone.hovering {
  // styles when files are being dragged over the dropzone (independent of the disabled state)
}
```


Contributing
------------------------------------------------------------------------------

See the [Contributing](CONTRIBUTING.md) guide for details.


License
------------------------------------------------------------------------------

This project is licensed under the [MIT License](LICENSE.md).

[npm-badge]: https://img.shields.io/npm/v/ember-file-drop-zone.svg
[npm-badge-url]: https://www.npmjs.com/package/ember-file-drop-zone
[travis-badge]: https://img.shields.io/travis/st-h/ember-file-drop-zone/master.svg?label=TravisCI
[travis-badge-url]: https://travis-ci.org/st-h/ember-file-drop-zone
[codeclimate-badge]: https://api.codeclimate.com/v1/badges/7bb1e87f845bf2cf5cb8/maintainability
[codeclimate-badge-url]: https://codeclimate.com/github/st-h/ember-file-drop-zone/maintainability
[ember-observer-badge]: http://emberobserver.com/badges/ember-file-drop-zone.svg
[ember-observer-badge-url]: http://emberobserver.com/addons/ember-file-drop-zone
[dependencies-badge]: https://img.shields.io/david/st-h/ember-file-drop-zone.svg
[dependencies-badge-url]: https://david-dm.org/st-h/ember-file-drop-zone
[devDependencies-badge]: https://img.shields.io/david/dev/st-h/ember-file-drop-zone.svg
[devDependencies-badge-url]: https://david-dm.org/st-h/ember-file-drop-zone#info=devDependencies
