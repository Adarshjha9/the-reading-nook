import { useEffect, useState } from "react";

import { publicCoverUrl } from "@/lib/store";
import { cn } from "@/lib/utils";

const coverPalettes = [
  "bg-cover-sage text-cover-ink",
  "bg-cover-saffron text-cover-ink",
  "bg-cover-rose text-cover-ink",
  "bg-cover-sky text-cover-ink",
  "bg-cover-plum text-cover-light",
];

type BookArtworkProps = {
  title: string;
  category: string;
  coverPath?: string | null;
  variant?: number;
  className?: string;
};

export function BookArtwork({
  title,
  category,
  coverPath,
  variant = 0,
  className,
}: BookArtworkProps) {
  const [imageFailed, setImageFailed] = useState(false);
  const imageUrl = publicCoverUrl(coverPath);
  const showImage = Boolean(imageUrl && !imageFailed);
  const palette = coverPalettes[Math.abs(variant) % coverPalettes.length] ?? coverPalettes[0];

  useEffect(() => setImageFailed(false), [coverPath]);

  return (
    <div
      role="img"
      aria-label={`${title} book cover`}
      className={cn("relative isolate aspect-[3/4] overflow-hidden", className)}
    >
      {showImage && imageUrl ? (
        <img
          src={imageUrl}
          alt=""
          className="absolute inset-0 h-full w-full object-cover"
          onError={() => setImageFailed(true)}
        />
      ) : (
        <div className={cn("relative flex h-full flex-col justify-between p-[10%]", palette)}>
          <span className="book-cover-ornament" aria-hidden="true" />
          <span className="relative z-10 text-[0.58rem] font-semibold uppercase tracking-[0.14em] opacity-80">
            Folio edition
          </span>
          <div className="relative z-10 flex min-h-0 flex-1 items-center">
            <p className="line-clamp-5 font-serif text-[clamp(1.05rem,2vw,2rem)] leading-[1.05]">
              {title}
            </p>
          </div>
          <span className="relative z-10 text-[0.6rem] font-semibold uppercase tracking-[0.12em] opacity-80">
            {category || "Digital book"}
          </span>
        </div>
      )}
    </div>
  );
}