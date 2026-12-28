# Changelog / تغییرات

## English

### 0.5 — Autumn Desktop

- Reworked the 32-bit base at commit `0a19ac579d6c3f3d4be737ef521d478ff441fa47`. Replaced the missing shared headers and incomplete link with typed C interfaces, an assembly entry with an owned GDT/stack, an IDT, a PIT tick, and a checked GRUB Multiboot2 boot path.
- Replaced the fixed framebuffer pointer with the bootloader-provided address, pitch, dimensions, and RGB masks. Added a bilingual panic screen and COM1 diagnostics.
- Added the glass desktop, a native read-only File Explorer, and a native Task Manager backed by a Rust cooperative scheduler. The C/Rust link needs no OS runtime.
- Added a live English/Persian switch, mirrored RTL layout, shaped Persian text, and Persian numeric readouts. Included bilingual docs and built-in documents.
- Replaced unbuilt or incomplete legacy paging, allocators, security marketing hooks, shell, syscall, scheduler, and graphics routines rather than presenting them as working features. No disk driver, desktop shell app, or extra utilities were added.
- Added offline asset checks, Rust unit tests, QEMU input/UI and panic probes, and BIOS ISO packaging. The original source license is MIT, as stated by the repository’s `LICENSE` file.

## فارسی

### ۰٫۵ — میزکار پاییزی

- بازسازی پایهٔ سی‌ودوبیتی در بازبینی `0a19ac579d6c3f3d4be737ef521d478ff441fa47`. سرآیندهای مفقود و پیوند ناقص، با رابط‌های نوع‌دار C، ورودی اسمبلی، GDT و پشتهٔ مستقل، IDT، تایمر PIT و مسیر کنترل‌شدهٔ بوت GRUB Multiboot2 جایگزین شدند.
- به‌جای آدرس ثابت بافر تصویر، آدرس، سطرگام، اندازه و اجزای رنگ از راه‌انداز گرفته می‌شوند. صفحهٔ توقف دوزبانه و گزارش خطای COM1 اضافه شدند.
- میزکار شیشه‌ای، فایل اکسپلورر فقط خواندنی و تسک منیجر متصل به زمان‌بند مشارکتی Rust اضافه شدند. پیوند C و Rust به محیط اجرایی سیستم‌عامل میزبان وابسته نیست.
- تغییر زبان در همان صفحه، چیدمان آینه‌ای راست‌به‌چپ، متن شکل‌داده‌شدهٔ فارسی، اعداد فارسی و مستندات و فایل‌های داخلی دوزبانه اضافه شدند.
- کد قدیمیِ ساخته‌نشده یا ناقصِ صفحه‌بندی، تخصیص حافظه، پوسته، فراخوانی سیستمی، زمان‌بندی، گرافیک و قابلیت‌های امنیتیِ صرفاً ادعاشده جایگزین شد. راه‌انداز دیسک، برنامهٔ پوسته یا ابزار اضافی به میزکار اضافه نشده است.
- کنترل دارایی‌ها، تست واحد Rust، تست ورودی و رابط در QEMU، آزمون توقف و ساخت ISO بایوس اضافه شد. مجوز اصلی کد مطابق `LICENSE` مخزن، MIT است.
