import { Component, ViewEncapsulation } from '@angular/core';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { SharedModule } from 'src/app/theme/shared/shared.module';
import Swal from 'sweetalert2';

import { NzTableModule, NzTableComponent, NzFilterTriggerComponent } from 'ng-zorro-antd/table';
import { NzDropDownModule } from 'ng-zorro-antd/dropdown';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';

import { AuthService } from '../../authentication/login/authService';
import { LogService } from 'src/app/services/logs-service/log.service';
import { ClientServiceService } from 'src/app/services/client-service/client-service.service';
import { ContestService } from 'src/app/services/contest-service/contest.service';
import { BidderService } from 'src/app/services/bidder-service/bidder.service';
import { ServiceService } from 'src/app/services/service-service/service.service';

@Component({
  selector: 'app-consult-public-offer-page',
  standalone: true,
  imports: [SharedModule, NzTableComponent, NzDropDownModule,
    NzTableModule, NzIconModule, NzButtonModule, NzInputModule, NzSwitchModule,
    FormsModule, NzFormModule, NzInputNumberModule,     NzSelectModule,
    NzCheckboxModule,
    ReactiveFormsModule],
  templateUrl: './consult-public-offer-page.html',
  styleUrls: ['./consult-public-offer-page.component.scss'],
  encapsulation: ViewEncapsulation.None
})
export default class ConsultPublicOfferPageComponent {
  listOfData: any[] = [];
  listOfDisplayData = [...this.listOfData];
  institutionList: any[] = [];
  bidderList: any[] = [];
  serviceList: any[] = [];
  selectedServices: number[] = [];
  rol = '';
  user = '';
  moduleKey = 'concursos_publicos';

  form: FormGroup;

  submitted = false;

  invalido(campo: string): boolean {
    const c = this.form.get(campo);
    return this.submitted && !!c && c.invalid;
  }
  can(action: 'view' | 'create' | 'edit' | 'delete'): boolean {
    return this.authService.can(this.moduleKey, action);
  }


  constructor(
    private fb: FormBuilder,
    private authService: AuthService,
    private logService: LogService,
    private clientService: ClientServiceService,
    private contestService: ContestService,
    private bidderService: BidderService,
    private serviceService: ServiceService
  ) {
    this.form = this.fb.group({
      id_institution: [null, Validators.required],
      contest_year: [null, Validators.required],
      procedure_number: ['', Validators.required],
      contest_type: [''],
      publication: ['', Validators.required],
      budget: [0, [Validators.required, Validators.min(0)]],
      id_winner: [null],
      award_date: [null],
      services: [[]]
    });

    this.rol = this.authService.getRole();
    this.user = this.authService.getEmail();

    this.contestService.getAllContests().subscribe(list => {
      this.listOfData = list;
      this.listOfDisplayData = [...this.listOfData];
      this.listOfFilterInstitucion = [...new Set(list.map((d: any) => d.institution_name ?? ''))];
      this.listOfFilterAnio = [...new Set(list.map((d: any) => String(d.contest_year ?? '')))];
      this.listOfFilterProcedimiento = [...new Set(list.map((d: any) => d.procedure_number ?? ''))];
      this.listOfFilterTipo = [...new Set(list.map((d: any) => d.contest_type ?? ''))];
      this.listOfFilterPublicacion = [...new Set(list.map((d: any) => d.publication ?? ''))];
      this.listOfFilterGanador = [...new Set(list.map((d: any) => d.winner_name ?? ''))];
    });

    this.clientService.getAllClient().subscribe(list => {
      this.institutionList = list.filter((item: any) => item.status === 'Active' || item.status === 'Activo');
    });

    this.bidderService.getAllBidders().subscribe(list => {
      this.bidderList = list;
    });

    this.serviceService.getAllServices().subscribe(list => {
      this.serviceList = list;
    });
  }

  onSubmit(): void {
    if (this.form.invalid) {
      this.submitted = true;
      this.form.markAllAsTouched();
      Swal.fire({ position: 'center', icon: 'error', title: 'Complete los campos requeridos.', showConfirmButton: false, timer: 1500 });
      return;
    }

    const payload = {
      id_institution: Number(this.form.value.id_institution),
      contest_year: Number(this.form.value.contest_year),
      procedure_number: this.form.value.procedure_number,
      contest_type: this.form.value.contest_type,
      publication: this.form.value.publication,
      budget: Number(this.form.value.budget),
      id_winner: this.form.value.id_winner ? Number(this.form.value.id_winner) : null,
      award_date: this.form.value.award_date
    };

    this.contestService.insertContestAsync(payload).subscribe((message) => {
      if (message && message.result === true) {
        const selectedServices = this.form.value.services ?? [];
        this.contestService.getAllContests().subscribe(list => {
          const createdContest = list.find((item: any) =>
            item.id_institution === payload.id_institution &&
            item.procedure_number === payload.procedure_number &&
            item.contest_year === payload.contest_year
          );

          if (createdContest && createdContest.id_contest) {
            this.syncContestServices(createdContest.id_contest, selectedServices);
          }
        });

        Swal.fire({ position: 'center', icon: 'success', title: 'Concurso registrado', showConfirmButton: false, timer: 1500 });
        this.logService.insertLogsAsync({
          description: 'Agregar Concurso: ' + payload.procedure_number,
          user: this.user,
          date: new Date().toISOString()
        }).subscribe(() => {});
        this.refreshData();
        this.submitted = false;
        this.form.reset({ services: [] });
      }
    });
  }

  onClear(): void {
    this.submitted = false;
    this.form.reset({ services: [] });
  }

  refreshData(): void {
    this.contestService.getAllContests().subscribe(list => {
      this.listOfData = list;
      this.listOfDisplayData = [...this.listOfData];
      this.listOfFilterInstitucion = [...new Set(list.map((d: any) => d.institution_name ?? ''))];
      this.listOfFilterAnio = [...new Set(list.map((d: any) => String(d.contest_year ?? '')))];
      this.listOfFilterProcedimiento = [...new Set(list.map((d: any) => d.procedure_number ?? ''))];
      this.listOfFilterTipo = [...new Set(list.map((d: any) => d.contest_type ?? ''))];
      this.listOfFilterPublicacion = [...new Set(list.map((d: any) => d.publication ?? ''))];
      this.listOfFilterGanador = [...new Set(list.map((d: any) => d.winner_name ?? ''))];
      this.applyFilters();
    });
  }

  syncContestServices(idContest: number, selectedServices: number[]): void {
    if (!idContest) {
      return;
    }

    this.contestService.getServicesByContestId(idContest).subscribe(existingServices => {
      const existingIds = (existingServices ?? []).map((service: any) => Number(service.id_service));
      const newIds = (selectedServices ?? []).map(Number);
      const toAdd = newIds.filter(id => !existingIds.includes(id));
      const toRemove = existingIds.filter(id => !newIds.includes(id));

      toAdd.forEach(id => {
        this.contestService.insertContestService({ id_contest: idContest, id_service: id }).subscribe();
      });

      if (this.authService.can('concursos_publicos', 'delete')) {
        toRemove.forEach(id => {
          this.contestService.deleteContestService(idContest, id).subscribe();
        });
      }
    });
  }

  syncContestBidders(idContest: number, participants: any[]): void {
    if (!idContest) return;

    this.contestService.getContestBidders(idContest).subscribe(existing => {
      const existingIds = (existing ?? []).map((p: any) => Number(p.id_bidder));
      const newIds = (participants ?? []).map((p: any) => Number(p.id_bidder));
      const toRemove = existingIds.filter(id => !newIds.includes(id));

      if (this.authService.can('concursos_publicos', 'delete')) {
        toRemove.forEach(id => {
          this.contestService.deleteContestBidder(idContest, id).subscribe();
        });
      }

      participants.forEach((p: any) => {
        this.contestService.updateContestBidder({
          id_contest: idContest,
          id_bidder: p.id_bidder,
          bid_mount: p.bid_mount
        }).subscribe();
      });
    });
  }

  async edit(item: any): Promise<void> {
    const institutionOptions = this.institutionList.map(i =>
      `<option value="${i.id_client}" ${Number(i.id_client) === Number(item.id_institution) ? 'selected' : ''}>${i.name}</option>`
    ).join('');

    const bidderOptions = this.bidderList.map(b =>
      `<option value="${b.id_bidder}" ${Number(b.id_bidder) === Number(item.id_winner) ? 'selected' : ''}>${b.name}</option>`
    ).join('');

    const contestTypeOptions = `
      <option value="" ${!item.contest_type ? 'selected' : ''}></option>
      <option value="Renovación" ${item.contest_type === 'Renovación' ? 'selected' : ''}>Renovación</option>
    `;

    const [selectedServiceIds, existingParticipants] = await Promise.all([
      new Promise<number[]>((resolve) => {
        this.contestService.getServicesByContestId(item.id_contest).subscribe((services: any[]) => {
          resolve((services ?? []).map((service: any) => Number(service.id_service)));
        });
      }),
      new Promise<any[]>((resolve) => {
        this.contestService.getContestBidders(item.id_contest).subscribe((list: any[]) => resolve(list ?? []));
      })
    ]);

    const serviceCheckboxes = this.serviceList.map(service =>
      `<label class="offer-service-checkbox"><input type="checkbox" value="${service.id_service}" class="offer-service-check" ${selectedServiceIds.includes(Number(service.id_service)) ? 'checked' : ''}> ${service.name}</label>`
    ).join('');

    const bidderSelectOptions = this.bidderList.map(b =>
      `<option value="${b.id_bidder}">${b.name}</option>`
    ).join('');

    const canDeleteParticipants = this.authService.can('concursos_publicos', 'delete');
    const participantRowsHtml = existingParticipants.map(p => {
      const isWinner = item.id_winner && Number(p.id_bidder) === Number(item.id_winner);
      const badge = isWinner ? ' <span class="badge bg-success">GANADOR</span>' : '';
      const removeCell = canDeleteParticipants
        ? '<td><button type="button" class="btn btn-sm btn-danger btn-remove-participant">X</button></td>'
        : '<td></td>';
      return `<tr data-bidder="${p.id_bidder}"><td>${p.bidder_name}${badge}</td><td><input type="number" class="swal2-input partic-mount" style="margin:0;width:140px" value="${p.bid_mount}"></td>${removeCell}</tr>`;
    }).join('');

    const participantTableHtml = participantRowsHtml
      ? `<table class="table table-sm table-bordered mb-2" id="participant-table"><thead><tr><th>Competencia</th><th>Monto</th><th></th></tr></thead><tbody>${participantRowsHtml}</tbody></table>`
      : `<div class="offer-detail-empty mb-2" id="participant-table">Sin competencia registrada</div>`;

    const newParticipantHtml =
      `<div class="offer-detail-grid mt-2">` +
        `<div class="offer-detail-item"><div class="offer-detail-label">Competencia</div><select id="swal-new-participant" class="swal2-input"><option value="">Seleccione competencia...</option>${bidderSelectOptions}</select></div>` +
        `<div class="offer-detail-item"><div class="offer-detail-label">Monto</div><input id="swal-new-participant-mount" type="number" class="swal2-input" placeholder="Monto"></div>` +
      `</div>`;

    Swal.fire({
      title: 'Modificar concurso',
      html:
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Información General</div>` +
          `<div class="offer-detail-grid">` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Institución</div><select id="swal-institution" class="swal2-input">${institutionOptions}</select></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Año</div><input id="swal-year" class="swal2-input" type="number" value="${item.contest_year ?? ''}" placeholder="Año"></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Número de procedimiento</div><input id="swal-procedure" class="swal2-input" value="${item.procedure_number ?? ''}" placeholder="Número"></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Tipo</div><select id="swal-type" class="swal2-input">${contestTypeOptions}</select></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Publicación</div><input id="swal-publication" class="swal2-input" value="${item.publication ?? ''}" placeholder="Publicación"></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Presupuesto</div><input id="swal-budget" class="swal2-input" type="number" value="${item.budget ?? 0}" placeholder="Presupuesto"></div>` +
          `</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Adjudicación</div>` +
          `<div class="offer-detail-grid">` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Ganador</div><select id="swal-winner" class="swal2-input"><option value="">Sin ganador</option>${bidderOptions}</select></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Fecha de adjudicación</div><input id="swal-award-date" class="swal2-input" type="date" value="${item.award_date ? item.award_date.split('T')[0] : ''}"></div>` +
          `</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Servicios</div>` +
          `<div class="offer-service-list">${serviceCheckboxes}</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Competencia</div>` +
          participantTableHtml +
          newParticipantHtml +
        `</div>`,
      showCancelButton: true,
      confirmButtonText: 'ACEPTAR',
      cancelButtonText: 'CANCELAR',
      customClass: {
        popup: 'offer-modal offer-modal--form',
        title: 'offer-modal-title',
        htmlContainer: 'offer-modal-body',
        confirmButton: 'offer-modal-confirm',
        cancelButton: 'offer-modal-cancel',
        actions: 'offer-modal-actions'
      },
      width: '52rem',
      didOpen: () => {
        const tbody = document.querySelector('#participant-table tbody');
        if (tbody) {
          tbody.addEventListener('click', (e: Event) => {
            const target = e.target as HTMLElement;
            if (target.classList.contains('btn-remove-participant')) {
              if (!this.authService.can('concursos_publicos', 'delete')) return;
              const tr = target.closest('tr') as HTMLTableRowElement;
              const bidId = tr?.getAttribute('data-bidder');
              if (bidId) {
                this.contestService.deleteContestBidder(item.id_contest, Number(bidId)).subscribe(() => {
                  tr.remove();
                });
              }
            }
          });
        }
        const newPartBtn = document.querySelector('#swal-new-participant');
        if (newPartBtn) {
          newPartBtn.addEventListener('change', () => {
            const select = document.getElementById('swal-new-participant') as HTMLSelectElement;
            const mountInput = document.getElementById('swal-new-participant-mount') as HTMLInputElement;
            const idBidder = Number(select.value);
            const mount = Number(mountInput.value) || 0;
            if (!idBidder) return;
            this.contestService.insertContestBidder({
              id_contest: item.id_contest,
              id_bidder: idBidder,
              bid_mount: mount
            }).subscribe(() => {
              const bidderObj = this.bidderList.find((b: any) => Number(b.id_bidder) === idBidder);
              const isWinner = Number(item.id_winner) === idBidder;
              const badge = isWinner ? ' <span class="badge bg-success">GANADOR</span>' : '';
              const table = document.getElementById('participant-table');
              let tbody = table?.querySelector('tbody');
              if (!tbody) {
                table?.remove();
                const newTable = document.createElement('table');
                newTable.id = 'participant-table';
                newTable.className = 'table table-sm table-bordered mb-2';
                newTable.innerHTML = '<thead><tr><th>Competencia</th><th>Monto</th><th></th></tr></thead><tbody></tbody>';
                table?.parentNode?.insertBefore(newTable, table);
                tbody = newTable.querySelector('tbody');
              }
              const tr = document.createElement('tr');
              tr.setAttribute('data-bidder', String(idBidder));
              const removeCell = canDeleteParticipants
                ? '<td><button type="button" class="btn btn-sm btn-danger btn-remove-participant">X</button></td>'
                : '<td></td>';
              tr.innerHTML = `<td>${bidderObj?.name ?? ''}${badge}</td><td><input type="number" class="swal2-input partic-mount" style="margin:0;width:140px" value="${mount}"></td>${removeCell}`;
              tbody?.appendChild(tr);
              select.value = '';
              mountInput.value = '';
            });
          });
        }
      },
      preConfirm: () => {
        const checkedBoxes = document.querySelectorAll('.offer-service-check:checked');
        const selectedServices = Array.from(checkedBoxes).map(cb => Number((cb as HTMLInputElement).value));

        const participantRows = document.querySelectorAll('#participant-table tbody tr');
        const participants: any[] = [];
        participantRows.forEach(row => {
          const bidId = Number(row.getAttribute('data-bidder'));
          const mountInput = row.querySelector('.partic-mount') as HTMLInputElement;
          participants.push({ id_bidder: bidId, bid_mount: Number(mountInput.value) || 0 });
        });

        return {
          id_institution: (document.getElementById('swal-institution') as HTMLSelectElement).value,
          contest_year: (document.getElementById('swal-year') as HTMLInputElement).value,
          procedure_number: (document.getElementById('swal-procedure') as HTMLInputElement).value,
          contest_type: (document.getElementById('swal-type') as HTMLInputElement).value,
          publication: (document.getElementById('swal-publication') as HTMLInputElement).value,
          budget: (document.getElementById('swal-budget') as HTMLInputElement).value,
          id_winner: (document.getElementById('swal-winner') as HTMLSelectElement).value,
          award_date: (document.getElementById('swal-award-date') as HTMLInputElement).value,
          services: selectedServices,
          participants: participants
        };
      }
    }).then((result) => {
      if (!result.isConfirmed || !result.value) return;

      const payload = {
        id_contest: item.id_contest,
        id_institution: Number(result.value.id_institution),
        contest_year: Number(result.value.contest_year),
        procedure_number: result.value.procedure_number,
        contest_type: result.value.contest_type,
        publication: result.value.publication,
        budget: Number(result.value.budget),
        id_winner: result.value.id_winner ? Number(result.value.id_winner) : null,
        award_date: result.value.award_date
      };

      this.contestService.updateContestAsync(payload).subscribe((message) => {
        if (message && message.result === true) {
          this.syncContestServices(item.id_contest, result.value.services);
          this.syncContestBidders(item.id_contest, result.value.participants);
          Swal.fire({ icon: 'success', title: 'Concurso actualizado', showConfirmButton: false, timer: 1500 });
          this.refreshData();
        }
      });
    });
  }

  async viewDetails(item: any): Promise<void> {
    const [services, participants] = await Promise.all([
      new Promise<any[]>((resolve) => {
        this.contestService.getServicesByContestId(item.id_contest).subscribe((list: any[]) => resolve(list ?? []));
      }),
      new Promise<any[]>((resolve) => {
        this.contestService.getContestBidders(item.id_contest).subscribe((list: any[]) => resolve(list ?? []));
      })
    ]);

    const serviceListHtml = services.length > 0
      ? `<ul class="offer-detail-services">${services.map(s => `<li>${s.name}</li>`).join('')}</ul>`
      : `<div class="offer-detail-empty">Sin servicios asignados</div>`;

    const formatDate = (d: any) => {
      if (!d) return 'Sin fecha';
      const date = new Date(d);
      return date.toLocaleDateString('es-CR', { day: '2-digit', month: '2-digit', year: 'numeric' });
    };

    const formatCurrency = (v: any) => {
      return Number(v || 0).toLocaleString('es-CR', { style: 'currency', currency: 'CRC', minimumFractionDigits: 2 });
    };

    const participantsRowsHtml = participants.map(p => {
      const isWinner = item.id_winner && Number(p.id_bidder) === Number(item.id_winner);
      const badge = isWinner
        ? '<span class="badge bg-success ms-2">GANADOR</span>'
        : '';
      return `<tr><td>${p.bidder_name ?? ''}${badge}</td><td style="text-align:right">${formatCurrency(p.bid_mount)}</td></tr>`;
    }).join('');

    const participantsHtml = participants.length > 0
      ? `<table class="table table-sm table-bordered mb-0">
           <thead><tr><th>Competencia</th><th style="text-align:right">Monto Ofertado</th></tr></thead>
           <tbody>${participantsRowsHtml}</tbody>
         </table>`
      : `<div class="offer-detail-empty">Sin competencia registrada</div>`;

    Swal.fire({
      title: 'Detalle de Concurso',
      html:
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Información General</div>` +
          `<div class="offer-detail-grid">` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Institución</div><div class="offer-detail-value">${item.institution_name ?? ''}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Año</div><div class="offer-detail-value">${item.contest_year ?? ''}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Número de procedimiento</div><div class="offer-detail-value">${item.procedure_number ?? ''}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Tipo</div><div class="offer-detail-value">${item.contest_type ?? 'Sin tipo'}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Publicación</div><div class="offer-detail-value">${item.publication ?? ''}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Presupuesto</div><div class="offer-detail-value">${formatCurrency(item.budget)}</div></div>` +
          `</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Adjudicación</div>` +
          `<div class="offer-detail-grid">` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Ganador</div><div class="offer-detail-value">${item.winner_name ?? 'Sin ganador'}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Fecha de adjudicación</div><div class="offer-detail-value">${formatDate(item.award_date)}</div></div>` +
          `</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Servicios</div>` +
          serviceListHtml +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Competencia</div>` +
          participantsHtml +
        `</div>`,
      confirmButtonText: 'CERRAR',
      customClass: {
        popup: 'offer-modal offer-modal--form',
        title: 'offer-modal-title',
        htmlContainer: 'offer-modal-body',
        confirmButton: 'offer-modal-confirm'
      },
      width: '52rem'
    });
  }

  deleteContest(id_contest: number): void {
    if (!this.authService.can('concursos_publicos', 'delete')) return;
    Swal.fire({
      title: '¿Desea eliminar este concurso?',
      icon: 'warning',
      showCancelButton: true,
      confirmButtonText: 'Sí, eliminar',
      cancelButtonText: 'Cancelar',
      customClass: {
        popup: 'offer-modal offer-modal--warning',
        title: 'offer-modal-title',
        htmlContainer: 'offer-modal-body',
        confirmButton: 'offer-modal-confirm',
        cancelButton: 'offer-modal-cancel',
        actions: 'offer-modal-actions'
      },
      width: '26rem'
    }).then((result) => {
      if (!result.isConfirmed) return;

      this.contestService.deleteContestAsync(id_contest).subscribe((message) => {
        if (message && message.result === true) {
          Swal.fire({
            position: 'center',
            icon: 'success',
            title: 'Concurso eliminado',
            showConfirmButton: false,
            timer: 1500,
            customClass: {
              popup: 'offer-modal offer-modal--success',
              title: 'offer-modal-title',
              htmlContainer: 'offer-modal-body'
            }
          });

          this.refreshData();
        }
      });
    });
  }

  searchValue = '';
  visible = false;

  filterInstitucion: string[] = [];
  filterAnio: string[] = [];
  filterProcedimiento: string[] = [];
  filterTipo: string[] = [];
  filterPublicacion: string[] = [];
  filterGanador: string[] = [];

  visibleInstitucion = false;
  visibleAnio = false;
  visibleProcedimiento = false;
  visibleTipo = false;
  visiblePublicacion = false;
  visibleGanador = false;

  listOfFilterInstitucion: string[] = [];
  listOfFilterAnio: string[] = [];
  listOfFilterProcedimiento: string[] = [];
  listOfFilterTipo: string[] = [];
  listOfFilterPublicacion: string[] = [];
  listOfFilterGanador: string[] = [];

  toggleFilter(filter: string[], value: string): void {
    const idx = filter.indexOf(value);
    if (idx === -1) {
      filter.push(value);
    } else {
      filter.splice(idx, 1);
    }
    this.applyFilters();
  }

  resetFilters(): void {
    this.filterInstitucion = [];
    this.filterAnio = [];
    this.filterProcedimiento = [];
    this.filterTipo = [];
    this.filterPublicacion = [];
    this.filterGanador = [];
    this.listOfDisplayData = [...this.listOfData];
  }

  applyFilters(): void {
    this.listOfDisplayData = this.listOfData.filter((item: any) => {
      if (this.filterInstitucion.length && !this.filterInstitucion.includes(item.institution_name)) return false;
      if (this.filterAnio.length && !this.filterAnio.includes(String(item.contest_year ?? ''))) return false;
      if (this.filterProcedimiento.length && !this.filterProcedimiento.includes(item.procedure_number)) return false;
      if (this.filterTipo.length && !this.filterTipo.includes(item.contest_type)) return false;
      if (this.filterPublicacion.length && !this.filterPublicacion.includes(item.publication)) return false;
      if (this.filterGanador.length && !this.filterGanador.includes(item.winner_name)) return false;
      return true;
    });
  }

  reset(): void {
    this.searchValue = '';
    this.listOfDisplayData = [...this.listOfData];
  }

  search(): void {
    this.visible = false;
    this.listOfDisplayData = this.listOfData.filter((item: any) => {
      const text = `${item.institution_name ?? ''} ${item.procedure_number ?? ''} ${item.contest_type ?? ''}`.toLowerCase();
      return text.includes(this.searchValue.toLowerCase());
    });
  }
}

