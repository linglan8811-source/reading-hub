import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';

const chunk = z.object({
	text: z.string(),
	type: z.enum(['chunk', 'collocation', 'formulaic', 'sentence-frame']).optional(),
	meaning: z.string(),
	/** A new sentence (not from the post) showing the phrase in use. */
	example: z.string().optional(),
	note: z.string().optional(),
});

const posts = defineCollection({
	loader: glob({ base: './src/content/posts', pattern: '**/*.{md,mdx}' }),
	schema: z.object({
		title: z.string(),
		date: z.coerce.date().optional(),
		description: z.string().optional().default(''),
		tags: z.array(z.string()).default([]),
		source: z.string().optional(),
		cover: z.string().optional(),
		speaker: z.string().optional(),
		format: z.string().optional(),
		language: z.enum(['English', 'Chinese', 'Bilingual']).optional(),
		purpose: z.string().optional(),
		chunks: z.array(chunk).optional(),
	}),
});

export const collections = { posts };
