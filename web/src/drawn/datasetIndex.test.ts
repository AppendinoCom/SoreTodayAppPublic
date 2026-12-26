import { describe, expect, it } from 'vitest';
import { datasetIndexOf, pictureOf } from './datasetIndex';

const revision = '0123456789abcdef0123456789abcdef01234567';
const index = datasetIndexOf({ revision, files: { '0294': '0294-abc', '0295': '../x' } })!;
const curl = { name: 'Curl', movement_id: '0294', thumbnail_url: null };

describe('the pictures of the dataset', () => {
  it('belong to the library exercise, at the commit of the index', () => {
    const folder = `https://cdn.jsdelivr.net/gh/hasaneyldrm/exercises-dataset@${revision}`;
    expect(pictureOf(curl, index)).toEqual({
      still: `${folder}/images/0294-abc.jpg`,
      animation: `${folder}/videos/0294-abc.gif`,
    });
  });

  it('stand back for the video of the exercise and where there is none', () => {
    const still = 'https://img.youtube.com/vi/x/mqdefault.jpg';
    expect(pictureOf({ ...curl, thumbnail_url: still }, index)).toBeNull();
    expect(pictureOf({ ...curl, movement_id: null }, index)).toBeNull();
    expect(pictureOf({ ...curl, movement_id: '0295' }, index)).toBeNull();
    expect(pictureOf(undefined, index)).toBeNull();
  });

  it('are none in a file that is not an index', () => {
    expect(datasetIndexOf(null)).toBeNull();
    expect(datasetIndexOf({ revision: 'main', files: {} })).toBeNull();
    expect(datasetIndexOf({ revision, files: null })).toBeNull();
  });
});
