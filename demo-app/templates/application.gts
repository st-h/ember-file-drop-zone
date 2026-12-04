import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { on } from '@ember/modifier';
import { pageTitle } from 'ember-page-title';
import FileDropZone from '#src/components/file-drop-zone.gts';

class Demo extends Component {
  @tracked dropZoneDisabled = false;
  @tracked files: File[] = [];
  @tracked fileCount = 0;

  @action
  addFiles(files: File[]) {
    this.files = [...this.files, ...files];
  }

  @action
  countFiles(files: File[]) {
    this.fileCount += files.length;
  }

  @action
  toggleEnabled() {
    this.dropZoneDisabled = !this.dropZoneDisabled;
  }

  <template>
    <h1 id="title">ember-file-drop-zone</h1>

    <main>
      <section>
        <FileDropZone
          @onDrop={{this.addFiles}}
          @disabled={{this.dropZoneDisabled}}
          as |state|
        >
          {{#if this.dropZoneDisabled}}
            dropping files is currently disabled...
          {{else if state.hovering}}
            now let it all go...
          {{else if state.dragging}}
            yes, yes... here it is...
          {{else}}
            just drop your files here...
          {{/if}}
        </FileDropZone>

        <input
          type="checkbox"
          id="dropzone-active-checkbox"
          checked={{this.dropZoneDisabled}}
          {{on "change" this.toggleEnabled}}
        />
        <label for="dropzone-active-checkbox">dropzone disabled</label>

        <h3>file drop history</h3>
        <ul>
          {{#each this.files as |file|}}
            <li>{{file.name}} - {{file.size}} bytes</li>
          {{/each}}
        </ul>
      </section>

      <section>
        <FileDropZone @onDrop={{this.countFiles}} as |state|>
          {{#if state.hovering}}
            now let it all go...
          {{else if state.dragging}}
            yes, yes... here it is...
          {{else}}
            or drop them here to count them...
          {{/if}}
        </FileDropZone>

        <div>files counted: {{this.fileCount}}</div>
      </section>
    </main>
  </template>
}

<template>
  {{pageTitle "ember-file-drop-zone"}}
  <Demo />
</template>
