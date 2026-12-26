import '@testing-library/jest-dom/vitest';

globalThis.requestAnimationFrame = (callback: FrameRequestCallback) => {
  return setTimeout(callback, 16);
};

globalThis.cancelAnimationFrame = (id: number) => {
  clearTimeout(id);
};
