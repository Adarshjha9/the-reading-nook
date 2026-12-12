# The Reading Nook

Build a clean, modern, light-themed eBook store web application connected to Supabase.



1. Storefront & Side-Drawer Preview:

- Display eBooks in a clean responsive grid with cover image, title, category, and price.

- Clicking any book opens a right-side slide-over drawer showing a 4-image cover gallery (with clickable thumbnails), detailed description, page count, price, and an "Add to Cart" button.



2. Guest Cart & Instant Checkout:

- Include a slide-out shopping cart drawer with item count badge and total price.

- No customer login required. At checkout, collect only Customer Name and Email, then trigger Razorpay payment checkout.

- Upon successful payment, verify the transaction and immediately unlock a secure, temporary download link (Signed URL) from a private Supabase Storage bucket so the user can download the PDF right away.



3. Protected Admin Dashboard (/admin):

- Add an email/password login strictly for the admin at /admin.

- Inside the dashboard, show total revenue, total orders, and a list of recent purchases. Every basic details and edit I do with adim account 

- Provide a form to add/edit books: upload up to 4 cover images to a public bucket, upload the main eBook PDF to a private bucket, and set title, description, category, and price.



Also make sure make it look good.

This project was built with [Lovable](https://lovable.dev).

## Build with Lovable

Continue developing this project in the [Lovable editor](https://lovable.dev/projects/7e27bd05-f71a-41b1-a4df-b3f627269130).

- **Ship faster**: describe what you want to build and Lovable handles the code.
- **Stay in sync**: every change made in Lovable is committed straight to this repository.
- **Full ownership**: this code is yours. Push to `main` on GitHub and your changes sync back into Lovable, ready for your next prompt.

## Development

Prefer working locally? You need Node.js and npm — [install with nvm](https://github.com/nvm-sh/nvm#installing-and-updating).

```sh
git clone <this-repository-url>
cd <repository-name>
npm i
npm run dev
```
