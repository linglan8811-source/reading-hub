import rss from '@astrojs/rss';
import type { APIContext } from 'astro';
import { getSortedPosts, url } from '../lib/posts';

export async function GET(context: APIContext) {
	const posts = await getSortedPosts();
	return rss({
		title: 'Reading Hub',
		description: 'Read native English, learn the phrases that matter.',
		site: context.site!,
		items: posts.map((p) => ({
			title: p.data.title,
			description: p.data.description,
			pubDate: p.data.date,
			link: url(`posts/${p.id}/`),
		})),
	});
}
