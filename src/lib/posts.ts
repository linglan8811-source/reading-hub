import { getCollection, type CollectionEntry } from 'astro:content';

export type Post = CollectionEntry<'posts'>;

/** All posts, newest first (posts without a date sink to the bottom). */
export async function getSortedPosts(): Promise<Post[]> {
	const posts = await getCollection('posts');
	return posts.sort((a, b) => (b.data.date?.getTime() ?? 0) - (a.data.date?.getTime() ?? 0));
}

/** Read-aloud pace: ~220 English words/min, ~400 CJK chars/min. */
export function readingStats(body: string): { minutes: number; words: number } {
	const text = body
		.replace(/```[\s\S]*?```/g, ' ')
		.replace(/!\[[^\]]*\]\([^)]*\)/g, ' ')
		.replace(/\[([^\]]*)\]\([^)]*\)/g, '$1');
	const en = (text.match(/[A-Za-z][A-Za-z'-]*/g) ?? []).length;
	const cjk = (text.match(/[一-鿿]/g) ?? []).length;
	return { minutes: Math.max(1, Math.round(en / 220 + cjk / 400)), words: en + cjk };
}

/** YouTube thumbnail from a source URL, when no cover is given. */
export function coverFor(post: Post): string | undefined {
	if (post.data.cover) return post.data.cover;
	const m = post.data.source?.match(/(?:youtu\.be\/|[?&]v=|\/shorts\/|\/embed\/)([\w-]{11})/);
	return m ? `https://img.youtube.com/vi/${m[1]}/hqdefault.jpg` : undefined;
}

export function formatDate(d?: Date): string {
	return d ? d.toLocaleDateString('en-CA', { timeZone: 'UTC' }) : '';
}

/** Join BASE_URL with a path, avoiding double slashes. */
export function url(path = ''): string {
	return `${import.meta.env.BASE_URL.replace(/\/$/, '')}/${path.replace(/^\//, '')}`;
}
