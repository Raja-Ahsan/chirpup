@push('scripts')
<script>
    (function () {
        const input = document.getElementById('preview_image');
        const preview = document.getElementById('imagePreview');
        const placeholder = document.getElementById('imagePlaceholder');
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
    })();
</script>
@endpush
