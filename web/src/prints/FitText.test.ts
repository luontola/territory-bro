import {describe, it} from "vitest";
import {expect} from "chai";
import {findLargestFittingSize} from "./FitText.ts";

describe("findLargestFittingSize", () => {
  it("returns max when max fits", () => {
    expect(findLargestFittingSize(7, 16, 0.25, () => true)).to.eql({size: 16, fits: true});
  });

  it("returns min and not fits when nothing fits", () => {
    expect(findLargestFittingSize(7, 16, 0.25, () => false)).to.eql({size: 7, fits: false});
  });

  it("returns min when only min fits", () => {
    expect(findLargestFittingSize(7, 16, 0.25, size => size <= 7)).to.eql({size: 7, fits: true});
  });

  it("returns the largest fitting size", () => {
    expect(findLargestFittingSize(7, 16, 0.25, size => size <= 12.3)).to.eql({size: 12.25, fits: true});
    expect(findLargestFittingSize(7, 16, 0.25, size => size <= 15.9)).to.eql({size: 15.75, fits: true});
    expect(findLargestFittingSize(7, 16, 0.25, size => size <= 7.1)).to.eql({size: 7, fits: true});
  });

  it("handles max smaller than or equal to min", () => {
    expect(findLargestFittingSize(7, 7, 0.25, size => size <= 7)).to.eql({size: 7, fits: true});
    expect(findLargestFittingSize(7, 6, 0.25, () => false)).to.eql({size: 7, fits: false});
  });
});
