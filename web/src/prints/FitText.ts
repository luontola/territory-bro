export const MIN_FONT_SIZE_PX = 7;
const STEP_PX = 0.25;

/**
 * Returns the largest font size between min and max (in steps of `step`)
 * for which `fits` returns true. Returns min if nothing fits.
 * Assumes that `fits` is monotonic: if a size fits, all smaller sizes fit too.
 */
export function findLargestFittingSize(min: number, max: number, step: number,
                                       fits: (size: number) => boolean): { size: number, fits: boolean } {
  if (fits(max)) {
    return {size: max, fits: true};
  }
  let lo = 0; // index of the largest size known to fit (or min if unknown)
  let hi = Math.floor((max - min) / step); // index of the smallest size known to not fit
  if (!fits(min)) {
    return {size: min, fits: false};
  }
  while (hi - lo > 1) {
    const mid = Math.floor((lo + hi) / 2);
    if (fits(min + mid * step)) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return {size: min + lo * step, fits: true};
}

/**
 * Makes the font smaller if the text would not fit the element's size.
 * The element must have a fixed size and `overflow: hidden`.
 * The font size defined in CSS is the maximum size.
 */
export class FitTextElement extends HTMLElement {
  #resizeObserver?: ResizeObserver;
  #mutationObserver?: MutationObserver;
  #scheduled = false;
  #onBeforePrint = () => this.fit();

  connectedCallback() {
    this.#resizeObserver = new ResizeObserver(() => this.#scheduleFit());
    this.#resizeObserver.observe(this);
    // e.g. the QR code is loaded later and it changes the text layout
    this.#mutationObserver = new MutationObserver(() => this.#scheduleFit());
    this.#mutationObserver.observe(this, {childList: true, subtree: true, characterData: true});
    window.addEventListener("beforeprint", this.#onBeforePrint);
    document.fonts?.ready.then(() => this.#scheduleFit());
    this.#scheduleFit();
  }

  disconnectedCallback() {
    this.#resizeObserver?.disconnect();
    this.#mutationObserver?.disconnect();
    window.removeEventListener("beforeprint", this.#onBeforePrint);
  }

  #scheduleFit() {
    if (this.#scheduled) {
      return;
    }
    this.#scheduled = true;
    requestAnimationFrame(() => {
      this.#scheduled = false;
      this.fit();
    });
  }

  fit() {
    if (!this.isConnected) {
      return;
    }
    this.style.fontSize = "";
    const max = parseFloat(getComputedStyle(this).fontSize);
    const fits = (size: number) => {
      this.style.fontSize = `${size}px`;
      return this.scrollHeight <= this.clientHeight
        && this.scrollWidth <= this.clientWidth;
    };
    const result = findLargestFittingSize(MIN_FONT_SIZE_PX, max, STEP_PX, fits);
    this.style.fontSize = result.size === max ? "" : `${result.size}px`;
    this.toggleAttribute("data-overflow", !result.fits);
  }
}
