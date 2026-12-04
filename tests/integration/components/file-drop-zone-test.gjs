import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import FileDropZone from '#src/components/file-drop-zone.gts';

module('Integration | Component | file-drop-zone', function (hooks) {
  setupRenderingTest(hooks);

  const createDropEvent = function (dataTransferInterface, files) {
    const dropEvent = new CustomEvent('drop', {
      bubbles: true,
      cancelable: true,
    });
    if (files) {
      dropEvent.dataTransfer = {
        types: ['Files'],
        items: files.map((f) => ({
          kind: 'file',
          getAsFile() {
            return f;
          },
        })),
      };
    } else if (dataTransferInterface) {
      dropEvent.dataTransfer = {
        types: ['Files'],
        files: [new File([], 'test-file-interface')],
      };
    } else {
      dropEvent.dataTransfer = {
        types: ['Files'],
        items: [
          {
            kind: 'file',
            getAsFile() {
              return new File([], 'test-file');
            },
          },
        ],
      };
    }
    return dropEvent;
  };

  const createDragEnterEvent = function (dataTransferInterface) {
    const event = new CustomEvent('dragenter', {
      bubbles: true,
      cancelable: true,
    });
    if (dataTransferInterface) {
      event.dataTransfer = {
        types: ['Files'],
        files: [null],
      };
    } else {
      event.dataTransfer = {
        types: ['Files'],
        items: [
          {
            kind: 'file',
            getAsFile() {
              return null;
            },
          },
        ],
      };
    }
    return event;
  };

  const createDragLeaveEvent = function () {
    const event = new CustomEvent('dragleave', {
      bubbles: true,
      cancelable: true,
    });
    event.dataTransfer = { types: ['Files'] };
    return event;
  };

  test('it renders', async function (assert) {
    await render(<template><FileDropZone /></template>);

    assert.strictEqual(this.element.textContent.trim(), '');

    // Template block usage:
    await render(
      <template>
        <FileDropZone>
          template block text
        </FileDropZone>
      </template>,
    );

    assert.strictEqual(this.element.textContent.trim(), 'template block text');
  });

  test('correct file is reported via DataTransferItemList', async function (assert) {
    assert.expect(2);

    const onDrop = function (files) {
      assert.strictEqual(files.length, 1);
      assert.strictEqual(
        'test-file',
        files[0].name,
        'dropped file name matches parameter provided by action',
      );
    };
    await render(<template><FileDropZone @onDrop={{onDrop}} /></template>);

    const editable = this.element.getElementsByClassName(
      'ember-file-drop-zone',
    )[0];
    await editable.dispatchEvent(createDropEvent()); // paste mock event
  });

  test('correct file is reported via DataTransfer interface', async function (assert) {
    assert.expect(2);

    const onDrop = function (files) {
      assert.strictEqual(files.length, 1);
      assert.strictEqual(
        'test-file-interface',
        files[0].name,
        'dropped file name matches parameter provided by action',
      );
    };
    await render(<template><FileDropZone @onDrop={{onDrop}} /></template>);

    const editable = this.element.getElementsByClassName(
      'ember-file-drop-zone',
    )[0];
    await editable.dispatchEvent(createDropEvent(true)); // paste mock event
  });

  test('accept filters by MIME type', async function (assert) {
    assert.expect(2);

    const pdf = new File([''], 'doc.pdf', { type: 'application/pdf' });
    const png = new File([''], 'image.png', { type: 'image/png' });

    const onDrop = function (files) {
      assert.strictEqual(files.length, 1);
      assert.strictEqual(files[0].name, 'doc.pdf');
    };
    const onDropRejected = function () {
      // not asserted here
    };
    await render(
      <template>
        <FileDropZone
          @accept="application/pdf"
          @onDrop={{onDrop}}
          @onDropRejected={{onDropRejected}}
        />
      </template>,
    );

    const zone = this.element.querySelector('.ember-file-drop-zone');
    await zone.dispatchEvent(createDropEvent(false, [pdf, png]));
  });

  test('accept filters by extension', async function (assert) {
    assert.expect(2);

    const pdf = new File([''], 'doc.pdf', { type: 'application/pdf' });
    const png = new File([''], 'image.png', { type: 'image/png' });

    const onDrop = function (files) {
      assert.strictEqual(files.length, 1);
      assert.strictEqual(files[0].name, 'doc.pdf');
    };
    const onDropRejected = function () {};
    await render(
      <template>
        <FileDropZone
          @accept=".pdf"
          @onDrop={{onDrop}}
          @onDropRejected={{onDropRejected}}
        />
      </template>,
    );

    const zone = this.element.querySelector('.ember-file-drop-zone');
    await zone.dispatchEvent(createDropEvent(false, [pdf, png]));
  });

  test('accept filters by wildcard MIME type', async function (assert) {
    assert.expect(3);

    const png = new File([''], 'image.png', { type: 'image/png' });
    const pdf = new File([''], 'doc.pdf', { type: 'application/pdf' });

    const onDrop = function (files) {
      assert.strictEqual(files.length, 1);
      assert.strictEqual(files[0].name, 'image.png');
    };
    const onDropRejected = function (files) {
      assert.strictEqual(files[0].name, 'doc.pdf');
    };
    await render(
      <template>
        <FileDropZone
          @accept="image/*"
          @onDrop={{onDrop}}
          @onDropRejected={{onDropRejected}}
        />
      </template>,
    );

    const zone = this.element.querySelector('.ember-file-drop-zone');
    await zone.dispatchEvent(createDropEvent(false, [png, pdf]));
  });

  test('accept with multiple types', async function (assert) {
    assert.expect(2);

    const pdf = new File([''], 'doc.pdf', { type: 'application/pdf' });
    const png = new File([''], 'image.png', { type: 'image/png' });
    const txt = new File([''], 'readme.txt', { type: 'text/plain' });

    const onDrop = function (files) {
      assert.strictEqual(files.length, 2);
    };
    const onDropRejected = function (files) {
      assert.strictEqual(files.length, 1);
    };
    await render(
      <template>
        <FileDropZone
          @accept="application/pdf,image/*"
          @onDrop={{onDrop}}
          @onDropRejected={{onDropRejected}}
        />
      </template>,
    );

    const zone = this.element.querySelector('.ember-file-drop-zone');
    await zone.dispatchEvent(createDropEvent(false, [pdf, png, txt]));
  });

  test('no accept arg passes all files to onDrop', async function (assert) {
    assert.expect(1);

    const pdf = new File([''], 'doc.pdf', { type: 'application/pdf' });
    const png = new File([''], 'image.png', { type: 'image/png' });

    const onDrop = function (files) {
      assert.strictEqual(files.length, 2);
    };
    await render(<template><FileDropZone @onDrop={{onDrop}} /></template>);

    const zone = this.element.querySelector('.ember-file-drop-zone');
    await zone.dispatchEvent(createDropEvent(false, [pdf, png]));
  });

  test('all files rejected calls only onDropRejected', async function (assert) {
    assert.expect(2);

    const png = new File([''], 'image.png', { type: 'image/png' });
    const txt = new File([''], 'readme.txt', { type: 'text/plain' });

    const onDrop = function () {
      assert.true(false, 'onDrop should not be called');
    };
    const onDropRejected = function (files) {
      assert.strictEqual(files.length, 2);
      assert.deepEqual(
        files.map((f) => f.name),
        ['image.png', 'readme.txt'],
      );
    };
    await render(
      <template>
        <FileDropZone
          @accept=".pdf"
          @onDrop={{onDrop}}
          @onDropRejected={{onDropRejected}}
        />
      </template>,
    );

    const zone = this.element.querySelector('.ember-file-drop-zone');
    await zone.dispatchEvent(createDropEvent(false, [png, txt]));
  });

  test('dragging files over dropzone should trigger action and set hovering', async function (assert) {
    const counts = [];
    const onDragEnter = (count) => counts.push(count);
    await render(
      <template>
        <FileDropZone @onDragEnter={{onDragEnter}} as |state|>
          dragging:
          {{state.dragging}}
          hovering:
          {{state.hovering}}
        </FileDropZone>
      </template>,
    );

    const editable = this.element.getElementsByClassName(
      'ember-file-drop-zone',
    )[0];
    await editable.dispatchEvent(createDragEnterEvent());
    await settled();
    assert.strictEqual(this.element.innerText, 'dragging: true hovering: true');
    assert.deepEqual(
      counts,
      [1],
      'onDragEnter is told how many files are dragged',
    );

    await editable.dispatchEvent(createDragLeaveEvent());
    await settled();
    assert.strictEqual(
      this.element.innerText,
      'dragging: false hovering: false',
    );
  });
  test('the dropped entries are handed over, read during the drop', async function (assert) {
    assert.expect(3);
    const folder = { isDirectory: true, name: 'album', fullPath: '/album' };
    const file = new File([], 'mix.wav');
    let readAfterDrop = false;
    const onDrop = function (files, entries) {
      assert.deepEqual(files, [file]);
      assert.deepEqual(entries, [folder], 'the entry of each dropped item');
      assert.false(readAfterDrop, 'read while the drop event ran');
    };
    await render(<template><FileDropZone @onDrop={{onDrop}} /></template>);

    const dropEvent = new CustomEvent('drop', {
      bubbles: true,
      cancelable: true,
    });
    dropEvent.dataTransfer = {
      types: ['Files'],
      items: [
        {
          kind: 'file',
          getAsFile: () => file,
          webkitGetAsEntry: () => (readAfterDrop ? null : folder),
        },
      ],
    };
    this.element
      .querySelector('.ember-file-drop-zone')
      .dispatchEvent(dropEvent);
    readAfterDrop = true;
    await settled();
  });

  test('without entry support the entries are empty', async function (assert) {
    assert.expect(2);
    const onDrop = function (files, entries) {
      assert.strictEqual(files.length, 1);
      assert.deepEqual(entries, []);
    };
    await render(<template><FileDropZone @onDrop={{onDrop}} /></template>);
    this.element
      .querySelector('.ember-file-drop-zone')
      .dispatchEvent(createDropEvent());
    await settled();
  });
});
