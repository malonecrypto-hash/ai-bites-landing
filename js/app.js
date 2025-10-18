// Email Form Submission Handler
const forms = ['heroForm', 'pricingForm', 'footerForm'];
const emailInputs = ['heroEmail', 'pricingEmail', 'footerEmail'];
const formSources = ['hero', 'pricing', 'footer']; // Track which form was used

// Initialize Supabase client (will be available after config.js loads)
let supabase = null;

// Check if Supabase is configured
function isSupabaseConfigured() {
  return typeof SUPABASE_CONFIG !== 'undefined' &&
         SUPABASE_CONFIG.url &&
         SUPABASE_CONFIG.anonKey &&
         SUPABASE_CONFIG.url !== 'https://YOUR_PROJECT_URL.supabase.co';
}

// Initialize Supabase when DOM loads
window.addEventListener('DOMContentLoaded', () => {
  // Check if Supabase JS library is loaded
  if (typeof window.supabase !== 'undefined' && isSupabaseConfigured()) {
    supabase = window.supabase.createClient(
      SUPABASE_CONFIG.url,
      SUPABASE_CONFIG.anonKey
    );
    console.log('✅ Supabase connected');
  } else {
    console.warn('⚠️ Supabase not configured. Using localStorage fallback.');
    console.warn('See SUPABASE_SETUP.md for setup instructions.');
  }

  // Initialize spots counter
  initializeSpotsCounter();

  // Initialize countdown timer
  initializeCountdown();

  // Track page view
  trackEvent('page_view', {
    'page_title': document.title,
    'page_location': window.location.href
  });
});

// Initialize all forms
forms.forEach((formId, index) => {
  const form = document.getElementById(formId);
  const emailInput = document.getElementById(emailInputs[index]);
  const source = formSources[index];

  form.addEventListener('submit', async (e) => {
    e.preventDefault();

    const email = emailInput.value.trim();

    // Basic email validation
    if (!isValidEmail(email)) {
      showError(emailInput, 'Please enter a valid email address');
      return;
    }

    // Clear any previous errors
    clearError(emailInput);

    // Disable submit button to prevent double-submission
    const submitButton = form.querySelector('button[type="submit"]');
    const originalButtonText = submitButton.textContent;
    submitButton.disabled = true;
    submitButton.textContent = 'Submitting...';

    // Submit email
    try {
      await submitEmail(email, source);

      // Show success modal
      showSuccessModal();

      // Reset form
      form.reset();

      // Update spots remaining counter
      updateSpotsRemaining();
    } catch (error) {
      const errorMessage = error.message || 'Something went wrong. Please try again.';
      showError(emailInput, errorMessage);
      console.error('Submission error:', error);
    } finally {
      // Re-enable submit button
      submitButton.disabled = false;
      submitButton.textContent = originalButtonText;
    }
  });
});

// Email validation function
function isValidEmail(email) {
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return emailRegex.test(email);
}

// Show error message
function showError(input, message) {
  // Remove any existing error
  clearError(input);

  // Add error styling
  input.classList.add('border-2', 'border-red-500');

  // Create error message element
  const errorDiv = document.createElement('div');
  errorDiv.className = 'text-red-500 text-sm mt-1 error-message';
  errorDiv.textContent = message;

  // Insert error message after input
  input.parentNode.insertBefore(errorDiv, input.nextSibling);
}

// Clear error message
function clearError(input) {
  input.classList.remove('border-2', 'border-red-500');
  const errorMsg = input.parentNode.querySelector('.error-message');
  if (errorMsg) {
    errorMsg.remove();
  }
}

// Submit email to backend
async function submitEmail(email, source = 'unknown') {
  // Use Supabase if configured, otherwise fallback to localStorage
  if (supabase) {
    return await submitToSupabase(email, source);
  } else {
    return await submitToLocalStorage(email, source);
  }
}

// Submit to Supabase
async function submitToSupabase(email, source) {
  try {
    const { data, error } = await supabase
      .from('waitlist')
      .insert([
        {
          email: email,
          source: source,
          user_agent: navigator.userAgent,
          referrer: document.referrer || null
        }
      ])
      .select();

    if (error) {
      // Handle duplicate email error
      if (error.code === '23505') {
        throw new Error('This email is already on the newsletter subscription!');
      }
      throw new Error(error.message);
    }

    // Track successful submission
    trackEmailSubmission(email, source);

    console.log('✅ Email saved to Supabase:', email);
    return { success: true, data };
  } catch (error) {
    console.error('Supabase error:', error);
    throw error;
  }
}

// Fallback: Submit to localStorage (for demo/testing)
async function submitToLocalStorage(email, source) {
  return new Promise((resolve, reject) => {
    setTimeout(() => {
      try {
        // Store in localStorage for demo purposes
        const waitlist = JSON.parse(localStorage.getItem('waitlistData') || '[]');

        // Check if email already exists
        if (waitlist.some(entry => entry.email === email)) {
          reject(new Error('This email is already on the newsletter subscription!'));
          return;
        }

        // Add new entry
        waitlist.push({
          email: email,
          source: source,
          timestamp: new Date().toISOString(),
          user_agent: navigator.userAgent,
          referrer: document.referrer || null
        });

        localStorage.setItem('waitlistData', JSON.stringify(waitlist));

        // Track submission
        trackEmailSubmission(email, source);

        console.log('✅ Email saved to localStorage:', email);
        resolve({ success: true });
      } catch (error) {
        reject(error);
      }
    }, 300);
  });
}

// Show success modal
function showSuccessModal() {
  const modal = document.getElementById('successModal');
  modal.classList.remove('hidden');

  // Track modal view
  trackEvent('success_modal_shown');

  // Auto-hide after 5 seconds
  setTimeout(() => {
    modal.classList.add('hidden');
  }, 5000);
}

// Update spots remaining counter
function updateSpotsRemaining() {
  const spotsElement = document.getElementById('spotsLeft');
  if (spotsElement) {
    const currentSpots = parseInt(spotsElement.textContent);
    const newSpots = Math.max(1, currentSpots - 1);
    spotsElement.textContent = newSpots;

    // Save to localStorage for persistence
    localStorage.setItem('spotsRemaining', newSpots);

    // Animate the change
    spotsElement.classList.add('text-yellow-500', 'font-bold');
    setTimeout(() => {
      spotsElement.classList.remove('text-yellow-500', 'font-bold');
    }, 1000);
  }
}

// Initialize spots counter
async function initializeSpotsCounter() {
  const spotsElement = document.getElementById('spotsLeft');
  if (!spotsElement) return;

  try {
    let totalSignups = 0;

    if (supabase) {
      // Get count from Supabase
      const { count, error } = await supabase
        .from('waitlist')
        .select('*', { count: 'exact', head: true });

      if (!error) {
        totalSignups = count;
      }
    } else {
      // Get count from localStorage
      const waitlist = JSON.parse(localStorage.getItem('waitlistData') || '[]');
      totalSignups = waitlist.length;
    }

    // Calculate remaining spots (starting from 500)
    const remainingSpots = Math.max(1, 500 - totalSignups);
    spotsElement.textContent = remainingSpots;
  } catch (error) {
    console.error('Error initializing spots counter:', error);
  }
}

// Analytics tracking (replace with your analytics service)
function trackEmailSubmission(email, source) {
  // Google Analytics example:
  if (typeof gtag !== 'undefined') {
    gtag('event', 'email_submission', {
      'event_category': 'engagement',
      'event_label': 'waitlist_signup',
      'form_source': source
    });
  }

  // Console log for debugging
  console.log('📧 Email submitted:', { email, source });
}

function trackEvent(eventName, data = {}) {
  // Google Analytics example:
  if (typeof gtag !== 'undefined') {
    gtag('event', eventName, data);
  }

  console.log('📊 Event tracked:', eventName, data);
}

// Smooth scroll for anchor links
document.querySelectorAll('a[href^="#"]').forEach(anchor => {
  anchor.addEventListener('click', function (e) {
    e.preventDefault();
    const target = document.querySelector(this.getAttribute('href'));
    if (target) {
      target.scrollIntoView({
        behavior: 'smooth',
        block: 'start'
      });
    }
  });
});

// Track scroll depth
let maxScrollDepth = 0;
window.addEventListener('scroll', () => {
  const scrollDepth = Math.round((window.scrollY / (document.documentElement.scrollHeight - window.innerHeight)) * 100);

  if (scrollDepth > maxScrollDepth) {
    maxScrollDepth = scrollDepth;

    // Track milestones
    if (maxScrollDepth >= 25 && maxScrollDepth < 50) {
      trackEvent('scroll_depth_25');
    } else if (maxScrollDepth >= 50 && maxScrollDepth < 75) {
      trackEvent('scroll_depth_50');
    } else if (maxScrollDepth >= 75 && maxScrollDepth < 100) {
      trackEvent('scroll_depth_75');
    } else if (maxScrollDepth >= 100) {
      trackEvent('scroll_depth_100');
    }
  }
});

// Close modal when clicking outside
document.getElementById('successModal').addEventListener('click', (e) => {
  if (e.target.id === 'successModal') {
    e.target.classList.add('hidden');
  }
});

// Keyboard accessibility for modal
document.addEventListener('keydown', (e) => {
  const modal = document.getElementById('successModal');
  if (e.key === 'Escape' && !modal.classList.contains('hidden')) {
    modal.classList.add('hidden');
  }
});

// Countdown Timer
function initializeCountdown() {
  // Set deadline to October 31, 2025 at 23:59:59
  const deadline = new Date('2025-10-31T23:59:59').getTime();

  // Update countdown every second
  const countdownInterval = setInterval(() => {
    const now = new Date().getTime();
    const timeLeft = deadline - now;

    // Calculate days, hours, minutes, seconds
    const days = Math.floor(timeLeft / (1000 * 60 * 60 * 24));
    const hours = Math.floor((timeLeft % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
    const minutes = Math.floor((timeLeft % (1000 * 60 * 60)) / (1000 * 60));
    const seconds = Math.floor((timeLeft % (1000 * 60)) / 1000);

    // Update all countdown elements
    updateCountdownElements(days, hours, minutes, seconds);

    // If countdown finished, clear interval and show expired message
    if (timeLeft < 0) {
      clearInterval(countdownInterval);
      updateCountdownElements(0, 0, 0, 0, true);
    }
  }, 1000);

  // Run once immediately to avoid flash
  const now = new Date().getTime();
  const timeLeft = deadline - now;
  const days = Math.floor(timeLeft / (1000 * 60 * 60 * 24));
  const hours = Math.floor((timeLeft % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
  const minutes = Math.floor((timeLeft % (1000 * 60 * 60)) / (1000 * 60));
  const seconds = Math.floor((timeLeft % (1000 * 60)) / 1000);
  updateCountdownElements(days, hours, minutes, seconds);
}

function updateCountdownElements(days, hours, minutes, seconds, expired = false) {
  // Update days display
  const daysElements = document.querySelectorAll('.countdown-days');
  daysElements.forEach(el => {
    el.textContent = expired ? '0' : days;
  });

  // Update hours display
  const hoursElements = document.querySelectorAll('.countdown-hours');
  hoursElements.forEach(el => {
    el.textContent = expired ? '00' : String(hours).padStart(2, '0');
  });

  // Update minutes display
  const minutesElements = document.querySelectorAll('.countdown-minutes');
  minutesElements.forEach(el => {
    el.textContent = expired ? '00' : String(minutes).padStart(2, '0');
  });

  // Update seconds display
  const secondsElements = document.querySelectorAll('.countdown-seconds');
  secondsElements.forEach(el => {
    el.textContent = expired ? '00' : String(seconds).padStart(2, '0');
  });

  // Show expired message if needed
  if (expired) {
    const expiredElements = document.querySelectorAll('.countdown-expired');
    expiredElements.forEach(el => {
      el.classList.remove('hidden');
    });

    const activeElements = document.querySelectorAll('.countdown-active');
    activeElements.forEach(el => {
      el.classList.add('hidden');
    });
  }
}
