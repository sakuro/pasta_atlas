// @vitest-environment node
import { describe, expect, it } from "vitest";
import { findImageLimitViolation, kibibytes } from "./image-limits";

const policy = { max_image_bytes: 2048, max_image_count: 2 };

describe("findImageLimitViolation", () => {
  it("accepts images within both limits", () => {
    expect(findImageLimitViolation([{ path: "a.jpg", size: 2048 }], policy)).toBeUndefined();
  });

  it("reports the count before the size", () => {
    const images = [
      { path: "a.jpg", size: 1 },
      { path: "b.jpg", size: 1 },
      { path: "c.jpg", size: 4096 },
    ];
    expect(findImageLimitViolation(images, policy)).toEqual({
      msgId: "upload-error-too-many-images",
      msgArgs: { count: 3, max: 2 },
    });
  });

  it("reports the first image above the size limit", () => {
    const images = [
      { path: "a.jpg", size: 1 },
      { path: "b.jpg", size: 2049 },
    ];
    expect(findImageLimitViolation(images, policy)).toEqual({
      msgId: "upload-error-image-too-large",
      msgArgs: { file: "b.jpg", max: 2 },
    });
  });
});

describe("kibibytes", () => {
  it("rounds down", () => {
    expect(kibibytes(655_360)).toBe(640);
    expect(kibibytes(2047)).toBe(1);
  });
});
