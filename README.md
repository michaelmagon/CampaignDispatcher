# Campaign Dispatcher

A proof-of-concept that simulates sending review requests to a list of recipients and tracks their delivery status in real time.

Built with Rails 7.1, PostgreSQL, Sidekiq + Redis, Hotwire (Turbo + Stimulus) and Tailwind CSS.

## Requirements

- Ruby 3.3.3
- PostgreSQL
- Redis

## Setup

```bash
bundle install

cp .env.example .env   # adjust REDIS_URL / DB password if needed

bin/rails db:setup     # create database and load schema
```

## Running

Start Postgres and Redis, then boot everything with one command:

```bash
bin/dev
```

This runs the web server, the Tailwind watcher, and the Sidekiq worker (see `Procfile.dev`).

- App: http://localhost:3000
- Sidekiq dashboard: http://localhost:3000/sidekiq (development only)

To run the processes separately instead:

```bash
bin/rails server
bin/rails tailwindcss:watch
bundle exec sidekiq -C config/sidekiq.yml
```

## Tests

```bash
bundle exec rspec
```

System specs run against a headless Chrome via Selenium.

## How it works

- A **Campaign** has many **Recipients**. Both track status via enums (`pending/processing/completed` and `queued/sent/failed`).
- The recipients field accepts bulk input of name and contact pairs (separated with a comma), which are parsed and saved as individual Recipient records when the campaign is created. Each line of the input creates a new recipient, so you can easily copy/paste from a spreadsheet.

- Creating a campaign and dispatching it enqueues `DispatchCampaignJob`, which processes recipients in batches and re-enqueues itself until none are left queued.
- Each "send" is simulated by the `RecipientDelivery` service with a short random delay, then the recipient is marked `sent`.
- Status changes broadcast **Turbo Streams** over Action Cable, so the recipient list and the "Sent X of Y" progress bar update live without a page refresh.

## Architectural decisions
- I extracted the RecipientDelivery service to encapsulate the delivery logic and make it easier to swap out the simulated send for a real provider later. This also makes it easier to create a unit test isolating the delivery logic from the job and the rest of the app. This is also usually how I would structure a real app, separate out business logic which allows a more solid unit test and easier to swap out the implementation later.

- Made a way to be able to demo failures by having any contact ending in `@fail.com` raise an error in the delivery service, which exercises the retry and failure logic in the job.

- For the campaign progress, I was deliberating between keeping it a turbo stream since it's a real-time update, but the requirement was to use Turbo Frame for it. I ended up with loading it from a source with Turbo Frame but still broadcast updates to it with Turbo Stream. The previous decision I had was to poll for updates every few seconds to keep the turbo frame updated, but this does add significant load with all the requests hitting.

- For the DispatchCampaignJob, I chose a pattern to load the recipients by batch and then re-enqueue itself until all batches are processed. Although this test app only has a few recipients, this pattern allows it to scale to much larger recipient lists.

- In terms of the retry logic, I decided to have the job itself handle retries for failed deliveries up to a max attempt count, rather than re-enqueueing a separate retry job. This keeps the retry logic close to the delivery logic and avoids the overhead of enqueuing separate jobs for retries.

- Consideration on adding locking to prevent multiple concurrent jobs processing the same campaign, but since the UI disables the "Send" button after the first click and this is a demo app, I opted to skip that for now.

- Added a reset button to reset the campaign and recipients back to their initial state, which is useful for demoing the app multiple times without having to create a new campaign each time.

- We've added a lock to the schedule job to prevent the campaign from being pickup twice.

## Future improvements

With more time:

- Real delivery (ActionMailer / Twilio) behind the `RecipientDelivery` service, plus a genuine failure path to exercise the retry logic.
- Authentication and per-account scoping of campaigns.
- Extract a customer model from the recipients, meaning a single customer record can have multiple deliveries across different campaigns, and the customer can be looked up in the UI to see all their deliveries and statuses.
- Also fix the contact attribute to be more structured, have a separate email and phone number field.
- With the separation of a phone number field, create a separate campaign type for SMS and Email.
- Build the full campaign builder with markup editor.
- A way to schedule campaigns for a future send time, and a dashboard to see upcoming scheduled campaigns.