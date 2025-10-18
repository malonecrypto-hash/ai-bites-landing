# AI Bites Landing Page

An impactful newsletter subscription landing page designed to attract business analysts, engineers/PMs, and executives who need curated AI intelligence.

## Features

- **Hero Section**: Bold value proposition with prominent email capture
- **Problem Framing**: Three persona-specific pain points (Analysts, Engineers, Executives)
- **Solution Showcase**: Weekly newsletter + AI-powered dashboard features
- **Pricing**: Founding member offer (50% off lifetime discount)
- **Social Proof**: Testimonials and trust signals
- **Multiple CTAs**: Email capture forms throughout the page
- **Success Modal**: Confirmation after email submission

## Tech Stack

- **HTML5**: Semantic markup
- **Tailwind CSS**: Utility-first CSS via CDN
- **Vanilla JavaScript**: Form validation and submission
- **Google Fonts**: Inter font family

## File Structure

```
landingPage/
├── index.html          # Main landing page
├── js/
│   └── app.js         # JavaScript for forms and interactions
├── css/               # (Reserved for custom CSS if needed)
└── images/            # (Reserved for images/logos)
```

## Getting Started

### Option 1: Open Directly
Simply open `index.html` in your browser:
```bash
open index.html
```

### Option 2: Local Server (Recommended)
For better development experience:

**Python 3:**
```bash
cd landingPage
python -m http.server 8000
# Visit: http://localhost:8000
```

**Node.js (http-server):**
```bash
npm install -g http-server
cd landingPage
http-server -p 8000
# Visit: http://localhost:8000
```

**PHP:**
```bash
cd landingPage
php -S localhost:8000
# Visit: http://localhost:8000
```

## Email Submission

Currently, email submissions are stored in **localStorage** for demo purposes.

### To Connect a Real Backend:

1. Open `js/app.js`
2. Find the `submitEmail()` function
3. Uncomment the fetch API code
4. Replace `YOUR_API_ENDPOINT` with your backend URL

**Example Integration:**

```javascript
async function submitEmail(email) {
  const response = await fetch('https://your-api.com/waitlist', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ email }),
  });

  if (!response.ok) {
    throw new Error('Failed to submit email');
  }

  return response.json();
}
```

### Backend Services You Can Use:

- **Mailchimp**: Email marketing platform with API
- **ConvertKit**: Creator-focused email marketing
- **Supabase**: Open-source Firebase alternative with PostgreSQL
- **Airtable**: Spreadsheet database with API
- **Google Sheets + Apps Script**: Free option for simple tracking
- **Custom API**: Build with Node.js/Express, Python/Flask, etc.

## Analytics Integration

The landing page includes tracking hooks for:
- Email submissions
- Scroll depth (25%, 50%, 75%, 100%)
- Modal views
- Page views

### To Enable Google Analytics:

1. Add your GA4 tracking code before `</head>`:
```html
<!-- Google tag (gtag.js) -->
<script async src="https://www.googletagmanager.com/gtag/js?id=G-XXXXXXXXXX"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());
  gtag('config', 'G-XXXXXXXXXX');
</script>
```

2. Replace `G-XXXXXXXXXX` with your Google Analytics ID

Events are automatically tracked via `trackEvent()` function in `app.js`.

## Customization

### Colors
The page uses a purple/yellow gradient theme. To change:
- Update Tailwind color classes in `index.html`
- Modify gradient classes (`.hero-gradient`, `.gradient-text`)

### Content
- **Headlines**: Edit directly in `index.html`
- **Testimonials**: Update Social Proof section
- **Pricing**: Modify Pricing section numbers
- **FAQ**: Add/remove questions in FAQ section

### Fonts
Currently uses Inter from Google Fonts. To change:
```html
<!-- Replace in <head> -->
<link href="https://fonts.googleapis.com/css2?family=Your+Font:wght@400;500;600;700;800&display=swap" rel="stylesheet">
```

Then update CSS:
```css
body {
  font-family: 'Your Font', sans-serif;
}
```

## Personas Addressed

Based on `PERSONA.md`, the landing page resonates with:

### 1. Business Analysts
- Pain: Missing competitor moves, pricing changes
- Solution: GTM-focused insights, rumor vs. confirmed labeling
- CTA: Save 5+ hours/week on market scanning

### 2. Engineers & PMs
- Pain: Missing model/API updates, scanning too many sources
- Solution: Frontier innovation tracking, practical applications
- CTA: Stay ahead of the AI curve

### 3. Executives
- Pain: Can't identify strategic risks/opportunities
- Solution: Strategic impact analysis, clear "So what?"
- CTA: Make decisions in minutes, not hours

## Mobile Responsiveness

The page is fully responsive with breakpoints:
- **Mobile**: < 640px
- **Tablet**: 640px - 1024px
- **Desktop**: > 1024px

Tailwind's responsive prefixes (`sm:`, `md:`, `lg:`) handle all breakpoints automatically.

## Performance Optimization

Current optimizations:
- Tailwind CSS loaded via CDN (consider PurgeCSS for production)
- Google Fonts preconnect for faster loading
- Minimal JavaScript dependencies

### For Production:

1. **Minify HTML/CSS/JS**
2. **Self-host Tailwind CSS** (remove CDN)
3. **Optimize images** (if you add any)
4. **Enable gzip compression**
5. **Add meta tags** for SEO

## Deployment

### Quick Deploy Options:

**Vercel:**
```bash
npm i -g vercel
cd landingPage
vercel
```

**Netlify:**
```bash
npm i -g netlify-cli
cd landingPage
netlify deploy
```

**GitHub Pages:**
1. Push to GitHub repo
2. Settings → Pages → Deploy from main branch
3. Choose `/landingPage` folder

**Cloudflare Pages:**
1. Connect GitHub repo
2. Set build directory to `landingPage`
3. Deploy

## SEO Optimization

Add these meta tags in `<head>`:

```html
<!-- Open Graph / Facebook -->
<meta property="og:type" content="website">
<meta property="og:url" content="https://yoursite.com/">
<meta property="og:title" content="AI Bites - Stop Drowning in AI News">
<meta property="og:description" content="Curated AI intelligence for executives, engineers, and analysts. Save 5+ hours/week.">
<meta property="og:image" content="https://yoursite.com/og-image.jpg">

<!-- Twitter -->
<meta property="twitter:card" content="summary_large_image">
<meta property="twitter:url" content="https://yoursite.com/">
<meta property="twitter:title" content="AI Bites - Stop Drowning in AI News">
<meta property="twitter:description" content="Curated AI intelligence for executives, engineers, and analysts. Save 5+ hours/week.">
<meta property="twitter:image" content="https://yoursite.com/og-image.jpg">

<!-- Favicon -->
<link rel="icon" type="image/png" href="/favicon.png">
```

## Testing Checklist

- [ ] Email validation works correctly
- [ ] All three forms submit successfully
- [ ] Success modal appears after submission
- [ ] Spots counter decrements
- [ ] Mobile responsive on all devices
- [ ] All CTAs are clickable
- [ ] Forms reset after submission
- [ ] Error messages display for invalid emails
- [ ] Analytics events fire (if integrated)
- [ ] Page loads quickly

## Next Steps

1. **Set up email backend** (Mailchimp, ConvertKit, custom API)
2. **Add Google Analytics** tracking code
3. **Create OG image** for social sharing (1200x630px)
4. **Add favicon** and app icons
5. **Deploy to production** (Vercel, Netlify, etc.)
6. **Test across browsers** (Chrome, Safari, Firefox, Edge)
7. **Run PageSpeed Insights** for optimization
8. **Set up email nurture sequence** for waitlist subscribers

## Support

For questions or issues, contact: malone.crypto.lee@gmail.com

---

**Launch Timeline**: January 2026
**Early Access**: December 2025
**Founding Member Spots**: 500
