# URL Shortener Development

## OVERVIEW

This is a url shortener project like bit.ly where user can signup and create multiple short links and then they can monitor the engagements of the
created short link based on visitors countries and cities. The shortlink codes are generated randomly using the alphanumeric formats.

## HOW IT WORKS?

1. Signup/login into their account
2. Create new short link and we will automatically generate the title of the newly shortlink from our background process.
3. Share the short link to the public
4. Track the short link engagements rates by checking the shortlink dashboard page
5. Generated shortlinks are unique and we have a retry mechanism up to 5 times to avoid collisions with other shortlinks codes. (For now we only generated up to 6 characters only and can be increased when we have more usage in future).

## CAPACITY

- Generated Code length: 6 characters
- Maximum code length allowed: 15 characters
- User have no shortlinks creation limits

## LIMITATIONS

- Possible collision even though it's very unlikely to happen considering alphanumeric + 6 characters usage for the created shortlinks codes
- Title generations will failed in silence because we didn't broadcast the title generations failure if the TitleFetcherWorker couldn't fetched the title from the page
- We don't support custom metadata usecase yet where user can probably target more which platforms the visits coming from such as visitors from facebook, X, LinkedIn, Threads, Tiktoks and many more.
- Visitors data creations is using Rails internal ActiveJobs which is not recommended for heavy lifting task if we have more usecase and more traffics in future. More recommended to use Sidekiq instead for better independent background job processor.
- We don't have any server logs monitoring tools set up to monitor any anomalies

## FUTURE IMPROVEMENTS

- Increase the shortlinks codes generations to 15 characters instead of 6 characters
- Better handler for title generations such as adding realtime notifier to broadcast the title generations succeed or failed.
- Integrate server monitoring tools for better server logs monitoring for early preventions
- Add custom metadata usecase

## SECURITY

- Auth flows
- User level data isolations
- Harder for attackers to guess other shortlinks codes because of alphanumeric + 6 characters usecase
- Rate limiting to avoid DDOS
