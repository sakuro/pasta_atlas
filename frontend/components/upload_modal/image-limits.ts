import type { UploadLimits } from "../../lib/api/client";

export interface ImageEntry {
  path: string;
  size: number;
}

export type ImageLimitViolation =
  | { msgId: "upload-error-too-many-images"; msgArgs: { count: number; max: number } }
  | { msgId: "upload-error-image-too-large"; msgArgs: { file: string; max: number } };

export const kibibytes = (bytes: number): number => Math.floor(bytes / 1024);

// File.size is the byte count S3 receives for the file part, so this agrees with the POST policy.
export const findImageLimitViolation = (
  images: ImageEntry[],
  limits: UploadLimits
): ImageLimitViolation | undefined => {
  if (images.length > limits.max_image_count) {
    return { msgId: "upload-error-too-many-images", msgArgs: { count: images.length, max: limits.max_image_count } };
  }
  const tooLarge = images.find((image) => image.size > limits.max_image_bytes);
  if (tooLarge) {
    return {
      msgId: "upload-error-image-too-large",
      msgArgs: { file: tooLarge.path, max: kibibytes(limits.max_image_bytes) },
    };
  }
  return undefined;
};
