+++
date = '2026-11-05T20:52:20+08:00'
draft = false
title = 'Reflections on AI Programming'
description = 'From AI-written code to products, careers, and what makes us human'
summary = 'Two months of letting AI write most of my code — the overfit flavor of generated code, small tools built for myself, why products matter more than technology, and what is left for people'
isCJKLanguage = false
categories = ['life']
tags = ['thoughts', 'ai', 'AI-Translated']
keywords = ["ai", "program"]
slug = 'thoughts-on-recent-ai-program'
+++

In August I wrote a post called "Reflections on Traditional Programming". Back then, the only things I let AI do for that backend service were generating structs and reviewing code — the architecture and the flow logic I wrote myself, the old-school way.

Two-odd months have passed, and in that time I've built quite a few things with AI. Most of the code I write at work now comes from AI too. Looking back at that post, I'm struck by how fast circumstances — and people — change, so I figured I'd ramble about it again.

## That Old-School Backend Service

Let's start with that backend service. It wasn't important and had little to do with the business, so I gave it a quick test and shipped it. Later it started throwing the occasional null pointer exception on API calls. This time I didn't go old-school; I had AI fix it. The problem wasn't complicated anyway — the response body format from an upstream API didn't quite match. AI took care of the whole loop: finding the problem, changing the code, testing. Constrained by the skill, it didn't over-engineer, and after the fix it ran fine.

## When AI Generates Code in Bulk

For that backend service, AI only made small patches, and never changed much at a time. The code at my company, on the other hand, I haven't written by hand in months — it's almost all AI-written, and generated in large chunks. Only when what AI produces is genuinely unusable, or explaining the fix would take more typing than writing it myself, do I hand-write a snippet as a sample for AI to follow.

From ChatGPT's explosive arrival in 2022 to my daily use of GPT 6.1 Sol now, the accuracy of AI-written code has improved enormously, but the flavor of the code is as hard to describe as ever — especially when it's generated in large chunks. I can't quite put it into words, but you can tell at a glance that AI wrote it. Early on I still had the patience to tidy it up; eventually I gave up. As long as it runs and the review doesn't turn up anything serious, I merge it.

I have one small observation about AI generating large chunks of code — not sure it counts as a problem. When I design a module, I usually abstract a layer first and then implement it, leaving room for future extension or iteration, even when there's nothing to extend. AI tends toward the concrete implementation, and then piles a bunch of helper functions around it — a bit "overfit", if you will. When extension is actually needed later, AI goes back and writes an abstract interface, but it's neither abstract nor concrete — a proper neither-fish-nor-fowl. It bothers me, but a colleague says he actually likes this style: my code, with all its abstraction, used to make his head hurt 😂

## Little Personal Vibe Projects

Besides work projects, I've built a few small tools for my own use over the past two months.

### Markdown to WeChat Official Account Formatting

Pure frontend, already deployed. You can try it at [https://tools.rainux.cn/md2wechat/](https://tools.rainux.cn/md2wechat/).

I built it because the Markdown converter I used before demanded a login every time, I didn't quite trust the platform, and I wasn't fond of some of the styles — so I had AI make one.

### Web Toolbox

Same story: I didn't trust the web tools I'd been using either, so I gathered the ones I use into a single page. Also pure frontend, deployed at [https://tools.rainux.cn/#/](https://tools.rainux.cn/#/).

### Hugo Theme

It started because I wanted a multi-document site, mainly for notes on various tech stacks and Chinese translations — the A2A protocol, ADK, and so on. I browsed the Hugo themes and none of them matched what I had in mind; they all assume a single-document site. After weighing the usual options — Docusaurus, Hugo, and Hexo — I decided to build a Hugo theme.

It's still in the self-use polishing stage and hasn't been formally released, but it's already accessible: [https://gh.heruos.top/](https://gh.heruos.top/)

I shipped the first two soon after AI produced them, but I've held off on releasing this Hugo theme. It's not mainly because I'm reading through the code line by line; it's more that I want to use it for a while first, find the rough edges, and simplify.

## Product Polish and Ongoing Service

Every day I see new software appearing online. Markdown editors alone — I see several a day claiming to replace Typora: Electron-based, Tauri 2-based, GPUI-based... I haven't tried them one by one, but since they're all AI-written, the features are probably fine.

With so much dazzling software out there, what could still draw me in? If something does, wouldn't it be safer and more satisfying to have AI copy it and build my own? I could even fork it, have AI rework it, and put a new sign on it.

Now that developing software is this cheap, technology is no longer the hard part; building a **product** may be what matters. Some say that in the AI programming era, "know why" and "taste" are the two things that matter. I agree — though "taste" may matter a bit more than "know why". Taste isn't just code flavor; it's product flavor. Most user feedback is unreliable, but the emotion behind it is real. Users don't actually care much how fancy the technology is, but if a product doesn't scratch their particular itch, they'll pass on it without a second thought.

Beyond the product itself, maintenance and support matter more than ever. How long will these proliferating apps be maintained? If something breaks, will it be fixed promptly? When it breaks, who's accountable?

These problems existed before the AI programming era, of course. GitHub is full of small personal projects. Early on, a burst of enthusiasm keeps them updated; after three days of fishing come two days of drying the nets — then two weeks of drying the nets... until the updates stop. What used to stop being updated was personal projects nobody counted on; now it's tools packaged as products, arriving in droves, with nobody to back the people using them.

Someone once said: nobody wants to pay for garbage written by AI. Now that AI's coding ability keeps growing, that line could use a tweak: nobody wants to pay for a product that hasn't been carefully polished and isn't being maintained.

## Career

Speaking of AI programming, you can't avoid the question of its impact on employment. The company has laid off a lot of people this year, and many project owners are gone too. When something breaks, all we can do is pull the code down, let AI make sense of it, and then let AI change it — and I often don't quite know what it changed or how it ended up. One of us has to run, the program or me. My boss sees that with so many people gone, the rest can hold things together with AI — apparently there's room to cut more. Rumors of further layoffs keep circulating, and hearing them long enough makes you think about a way out. While slacking off, I occasionally scroll job apps to see what the market is asking for. At my current skill level, I should be able to handle most of what the listings ask for. But in this hiring winter, how many IT jobs will be left?

I often think of the horse carriage and the car. After the car came along, nobody needed the carriage anymore; today it survives only as an attraction at tourist sites. AI programming's efficiency is real, and traditional IT jobs simply can't match it on the technical side — perhaps only the very best can still outdo AI on innovation or paradigm shifts. Not embracing AI programming is close to ignoring the car and clinging to the carriage.

I often hear that product managers and project managers now get development work done with AI. Maybe developers can try doing the product and project management work with AI too? If knowing frontend and backend earns you the title of full-stack engineer, could we extend that further — mastering the whole software engineering chain, handling discovery, product design, project planning, development, testing, and delivery alone — and become a **true full-stack engineer**? We used to joke that a full-stack engineer is really a do-everything engineer. Maybe that's just the mainstream from now on.

## Random Thoughts

AI really does improve efficiency, but it also leaves people busier. Looking back at technological progress, productivity gains have only raised our material standard of living; they've offered no answer to how to make people's inner lives better. Maybe that's not a question people in earlier eras needed to ask — if you can't even solve the material problem, the spiritual one is empty talk. If intelligence advances further, perhaps we won't need to compete for survival at all. Would people really be happy then? Schopenhauer said life is a ceaseless swing between desire and boredom. What desires would be left to pursue? Would there be nothing but lasting boredom? Unsatisfied, we suffer; satisfied, we're bored — would we then be bored out of our minds?

I forget where I heard this: human value lies not in surpassing machines, but in being able to feel and understand loneliness. It may sound a bit idealistic, but in a materially abundant future, it might be one of the pillars the human spirit still stands on.
