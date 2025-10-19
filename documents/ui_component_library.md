# UI Component Library - Recycler App

## Overview
This document defines the reusable UI components for the Recycler App based on the Figma designs. Each component includes specifications for consistent implementation across the application.

## Design Tokens

### Colors
```dart
// Primary Colors
static const Color primaryGreen = Color(0xFF3E8F68);
static const Color secondaryGreen = Color(0xFF66BB6A);
static const Color darkGreen = Color(0xFF2E6B4F);

// Accent Colors
static const Color primaryYellow = Color(0xFFFDBE44);
static const Color warningOrange = Color(0xFFFF9800);

// Neutral Colors
static const Color white = Color(0xFFFFFFFF);
static const Color lightGray = Color(0xFFFAFAFA);
static const Color mediumGray = Color(0xFFD3D3D3);
static const Color borderGray = Color(0xFFF1F1F1);
static const Color darkGray = Color(0xFF424242);
static const Color black = Color(0xFF000000);
```

### Typography
```dart
// Text Styles
static const TextStyle h1 = TextStyle(
  fontFamily: 'BeVietnamPro',
  fontWeight: FontWeight.bold,
  fontSize: 24,
  color: darkGray,
);

static const TextStyle h2 = TextStyle(
  fontFamily: 'BeVietnamPro',
  fontWeight: FontWeight.w600,
  fontSize: 20,
  color: darkGray,
);

static const TextStyle h3 = TextStyle(
  fontFamily: 'BeVietnamPro',
  fontWeight: FontWeight.w500,
  fontSize: 18,
  color: darkGray,
);

static const TextStyle bodyText = TextStyle(
  fontFamily: 'BeVietnamPro',
  fontWeight: FontWeight.normal,
  fontSize: 16,
  color: darkGray,
);

static const TextStyle caption = TextStyle(
  fontFamily: 'BeVietnamPro',
  fontWeight: FontWeight.normal,
  fontSize: 14,
  color: mediumGray,
);

static const TextStyle buttonText = TextStyle(
  fontFamily: 'BeVietnamPro',
  fontWeight: FontWeight.w600,
  fontSize: 16,
  color: white,
);
```

### Spacing
```dart
// Spacing System (4px base unit)
static const double xs = 4.0;   // Extra small
static const double sm = 8.0;   // Small
static const double md = 16.0;  // Medium
static const double lg = 24.0;  // Large
static const double xl = 32.0;  // Extra large
```

### Border Radius
```dart
static const double radiusSmall = 4.0;
static const double radiusMedium = 8.0;
static const double radiusLarge = 12.0;
static const double radiusXLarge = 16.0;
```

## Core Components

### 1. RecyclerButton

#### Primary Button
**Usage**: Main call-to-action buttons
**Specifications**:
- Background: Primary Yellow (#FDBE44)
- Text: White, Be Vietnam Pro SemiBold, 16px
- Height: 48px
- Border Radius: 8px
- Full width by default
- Minimum touch target: 44px

**States**:
- Default: Yellow background
- Pressed: Darker yellow (#E6A93D)
- Disabled: 50% opacity
- Loading: Spinner overlay

**Implementation**:
```dart
RecyclerButton.primary(
  text: 'Continue',
  onPressed: () {},
  isLoading: false,
  isEnabled: true,
)
```

#### Secondary Button
**Usage**: Secondary actions, cancel buttons
**Specifications**:
- Background: Light Gray (#FAFAFA)
- Text: Dark Gray, Be Vietnam Pro SemiBold, 16px
- Same dimensions as primary

#### Social Login Button
**Usage**: Third-party authentication
**Specifications**:
- Background: White
- Border: Light gray, 1px
- Icon + text horizontal layout
- Height: 48px
- Icons: Google, Facebook, Apple

### 2. RecyclerTextField

#### Standard Input Field
**Usage**: Email, password, name inputs
**Specifications**:
- Background: Light Gray (#FAFAFA)
- Border Radius: 8px
- Padding: 12px horizontal, 16px vertical
- Height: 48px
- Left icon support
- Right action support (show/hide password)

**States**:
- Default: Light gray background, border gray border (#F1F1F1)
- Focus: Yellow border (#FDBE44) 2px
- Error: Red border + error message below
- Disabled: Reduced opacity

**Implementation**:
```dart
RecyclerTextField(
  hintText: 'Enter email',
  prefixIcon: Icons.email_outlined,
  suffixIcon: Icons.visibility_outlined,
  keyboardType: TextInputType.emailAddress,
  validator: (value) => EmailValidator.validate(value),
)
```

#### OTP Input Field
**Usage**: One-time password verification
**Specifications**:
- 6 individual boxes
- Each box: 48x48px
- Background: Light Gray (#FAFAFA)
- Border: Border Gray (#F1F1F1)
- Border Radius: 8px
- Center-aligned text
- Font: Be Vietnam Pro Medium, 18px

**States**:
- Default: Light gray background
- Focus: Yellow border (#FDBE44)
- Filled: Darker text
- Error: Red border on all boxes

### 3. RecyclerCard

#### Standard Card
**Usage**: Content containers, list items
**Specifications**:
- Background: White
- Border Radius: 12px
- Shadow: 0px 2px 8px rgba(0,0,0,0.1)
- Padding: 16px default

#### Points Card
**Usage**: Dashboard points display
**Specifications**:
- White background with shadow
- Large number display (32px, bold)
- Icon + text layout
- Eye icon for visibility toggle
- Rounded corners (12px)

#### Transaction Card
**Usage**: Display transaction history items
**Specifications**:
- Background: White
- Border Radius: 12px
- Padding: 16px
- Shadow: Light shadow
- Left icon (transaction type)
- Title and subtitle
- Amount (right-aligned)
- Status indicator

**States**:
- Default: White background
- Pressed: Light Gray (#FAFAFA) background

### 4. RecyclerAppBar

#### Standard App Bar
**Usage**: Screen headers with navigation
**Specifications**:
- Height: 56px + safe area
- Background: Transparent or white
- Back button: 24px icon, dark gray
- Title: H2 style, centered or left-aligned
- Action buttons: 24px icons

#### Dashboard Header
**Usage**: Home screen header
**Specifications**:
- Background: Primary green with patterns
- Greeting text: White, H2 style
- Profile/notification icons
- Curved bottom edge (optional)

### 5. RecyclerBottomNavigation

**Usage**: Main app navigation
**Specifications**:
- Background: White
- Height: 80px (including safe area)
- 4-5 tabs maximum
- Active state: Yellow (#FDBE44) color + filled icon
- Inactive: Medium Gray (#D3D3D3) outline icons
- Labels: 12px text below icons
- Badge support for notifications

**Items**:
- Home: house icon
- Redeem: gift icon
- History: clock icon
- Profile: person icon

### 6. RecyclerIcon

**Usage**: Consistent iconography
**Specifications**:
- Style: Outlined/Linear
- Sizes: 16px, 20px, 24px, 32px
- Colors: Medium Gray (default), Orange (active), White (on dark)
- Touch targets: Minimum 44px for interactive icons

### 7. RecyclerDialog
**Usage**: Confirmation dialogs, alerts
**Specifications**:
- Background: White
- Border Radius: 16px
- Padding: 24px
- Max width: 320px
- Center-aligned content
- Title: Be Vietnam Pro SemiBold, 18px
- Body: Be Vietnam Pro Regular, 14px
- Button area: 16px top margin

**Actions**:
- Primary button: Yellow (#FDBE44)
- Secondary button: Light Gray (#FAFAFA)

### 8. RecyclerBadge

**Usage**: Notification counts, status indicators
**Specifications**:
- Background: Primary Yellow (#FDBE44) for notifications
- Background: Primary Green (#3E8F68) for success
- Background: Warning Orange (#FF9800) for warnings
- Text: White, Be Vietnam Pro SemiBold, 12px
- Min size: 20x20px
- Border Radius: 10px (circular)
- Positioned absolute on parent

### 9. RecyclerProgressIndicator

#### Circular Progress
**Usage**: Achievement progress, loading states
**Specifications**:
- Size: 40px, 60px, 80px variants
- Stroke width: 4px
- Colors: Primary Yellow (#FDBE44) (progress), Light Gray (#FAFAFA) (background)
- Animation: Smooth rotation

#### Linear Progress
**Usage**: Step indicators, form progress
**Specifications**:
- Height: 4px
- Border Radius: 2px
- Colors: Primary Yellow (#FDBE44) (progress), Light Gray (#FAFAFA) (background)

### 10. RecyclerListTile

**Usage**: Settings items, menu options
**Specifications**:
- Height: 56px minimum
- Padding: 16px horizontal
- Background: White
- Left icon: 24px (optional)
- Title: Be Vietnam Pro Medium, 16px
- Subtitle: Be Vietnam Pro Regular, 14px, Medium Gray (#D3D3D3)
- Right arrow: 16px, Medium Gray (#D3D3D3)

**States**:
- Default: White background
- Pressed: Light Gray (#FAFAFA) background

### 11. RecyclerChip

**Usage**: Filter tags, categories
**Specifications**:
- Height: 32px
- Padding: 8px horizontal
- Border Radius: 16px
- Text: Be Vietnam Pro Medium, 14px

**States**:
- Selected: Primary Yellow (#FDBE44) background, white text
- Unselected: Light Gray (#FAFAFA) background, dark gray text
- Disabled: Reduced opacity

## Layout Components

### 1. RecyclerScaffold

**Usage**: Base screen structure
**Features**:
- Safe area handling
- Keyboard avoidance
- Background gradient support
- App bar integration
- Bottom navigation integration

### 2. RecyclerContainer

**Usage**: Content sections with consistent spacing
**Specifications**:
- Padding: 16px default
- Margin: 0px default
- Background: Transparent default
- Border radius support
- Shadow support

### 3. RecyclerRow / RecyclerColumn

**Usage**: Flex layouts with consistent spacing
**Features**:
- Gap property for spacing between children
- Alignment options
- Flex properties
- Responsive behavior

## Specialized Components

### 1. OTPInputWidget

**Usage**: OTP verification screens
**Features**:
- 6-digit input
- Auto-focus progression
- Paste support
- Validation states
- Resend timer

### 2. PointsDisplayWidget

**Usage**: Points/balance display
**Features**:
- Large number formatting
- Currency/points suffix
- Visibility toggle
- Animation support
- Icon integration

### 3. TransactionListItem

**Usage**: Transaction history
**Features**:
- Service icon
- Transaction details
- Amount display
- Date formatting
- Status indicators
- Tap interaction

### 4. AchievementCard

**Usage**: Progress/achievement display
**Features**:
- Progress indicator
- Title and description
- Icon/illustration
- Action button
- Animation support

### 5. DealCard

**Usage**: Promotional content
**Features**:
- Background image/gradient
- Overlay text
- Call-to-action
- Horizontal scrolling
- Tap interaction

## Usage Guidelines

### Component Hierarchy
1. **Atoms**: Basic elements (buttons, inputs, icons)
2. **Molecules**: Simple combinations (input with label, card with content)
3. **Organisms**: Complex combinations (app bar, bottom nav, forms)
4. **Templates**: Page layouts
5. **Pages**: Complete screens

### Naming Convention
- **Prefix**: All components start with "Recycler"
- **Descriptive**: Clear purpose (RecyclerButton, not RButton)
- **Consistent**: Follow established patterns

### Customization
- **Theme Support**: All components respect app theme
- **Variants**: Size and style variants where appropriate
- **Overrides**: Allow style overrides when necessary
- **Accessibility**: Built-in accessibility features

### Performance
- **Lazy Loading**: Heavy components support lazy loading
- **Caching**: Image and icon caching
- **Optimization**: Efficient rendering and updates
- **Memory**: Proper disposal of resources

## Implementation Notes

### Flutter Specific
- Use `Theme.of(context)` for consistent theming
- Implement proper `StatefulWidget` lifecycle
- Support both light and dark themes
- Handle different screen sizes
- Implement proper accessibility semantics

### Testing
- Unit tests for component logic
- Widget tests for UI behavior
- Integration tests for user flows
- Accessibility testing
- Performance testing

### Documentation
- Each component should have:
  - Purpose and usage description
  - Parameter documentation
  - Code examples
  - Visual examples
  - Accessibility notes
  - Performance considerations