@push('scripts')
<script>
    (function () {
        function bindPreview(inputId, previewId, placeholderId) {
            const input = document.getElementById(inputId);
            const preview = document.getElementById(previewId);
            const placeholder = document.getElementById(placeholderId);
            if (!input || !preview || !placeholder) return;

            input.addEventListener('change', function () {
                const file = input.files && input.files[0];
                if (!file) return;

                const reader = new FileReader();
                reader.onload = function (event) {
                    preview.src = event.target.result;
                    preview.hidden = false;
                    placeholder.hidden = true;
                };
                reader.readAsDataURL(file);
            });
        }

        bindPreview('intro_image', 'introPreview', 'introPlaceholder');
        bindPreview('success_image', 'successPreview', 'successPlaceholder');
        bindPreview('fail_image', 'failPreview', 'failPlaceholder');

        const allChecks = document.querySelectorAll('input[name="all_instrument_ids[]"]');
        const mainChecks = document.querySelectorAll('input[name="main_instrument_ids[]"]');

        function syncMainAvailability() {
            const selectedAll = new Set(
                Array.from(allChecks)
                    .filter((el) => el.checked)
                    .map((el) => el.value)
            );

            mainChecks.forEach((el) => {
                const allowed = selectedAll.has(el.value);
                el.disabled = !allowed;
                if (!allowed) {
                    el.checked = false;
                }
            });
        }

        allChecks.forEach((el) => el.addEventListener('change', syncMainAvailability));
        syncMainAvailability();
    })();
</script>
@endpush
