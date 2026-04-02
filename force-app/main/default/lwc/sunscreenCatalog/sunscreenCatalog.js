import { LightningElement, wire } from 'lwc';
import getCatalog from '@salesforce/apex/SunscreenController.getCatalog';

export default class SunscreenCatalog extends LightningElement {
    minSpf;
    filterType = '';
    maxPrice;
    brand = '';

    products;
    errorMessage;
    isLoading = true;

    get filterTypeOptions() {
        return [
            { label: 'Cualquiera', value: '' },
            { label: 'Mineral', value: 'Mineral' },
            { label: 'Chemical', value: 'Chemical' },
            { label: 'Hybrid', value: 'Hybrid' }
        ];
    }

    get filters() {
        return {
            minSpf: this.minSpf === '' || this.minSpf === null || this.minSpf === undefined ? null : Number(this.minSpf),
            filterType: this.filterType || null,
            maxPrice:
                this.maxPrice === '' || this.maxPrice === null || this.maxPrice === undefined ? null : Number(this.maxPrice),
            brand: this.brand || null
        };
    }

    @wire(getCatalog, { filters: '$filters' })
    wiredCatalog({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.products = data;
            this.errorMessage = undefined;
        } else if (error) {
            this.products = [];
            this.errorMessage = this.normalizeError(error);
        }
    }

    handleMinSpfChange(event) {
        this.isLoading = true;
        this.minSpf = event.detail.value;
    }

    handleFilterTypeChange(event) {
        this.isLoading = true;
        this.filterType = event.detail.value;
    }

    handleMaxPriceChange(event) {
        this.isLoading = true;
        this.maxPrice = event.detail.value;
    }

    handleBrandChange(event) {
        this.isLoading = true;
        this.brand = event.detail.value;
    }

    normalizeError(error) {
        if (!error) return 'Error desconocido';
        if (Array.isArray(error.body)) {
            return error.body.map((e) => e.message).join(', ');
        }
        if (error.body && typeof error.body.message === 'string') {
            return error.body.message;
        }
        return 'Error al cargar el catálogo';
    }
}

