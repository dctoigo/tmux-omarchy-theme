# tmux-omarchy-theme

Tema para tmux que mostra em que diretório cada painel está, mesmo com Claude, Nano ou outro app ocupando a tela toda. As cores vêm do terminal e acompanham o tema do [Omarchy](https://omarchy.org).

![Prévia do tema com quatro painéis](assets/preview.png)

## O que ele mostra

- **Barra do topo, à esquerda:** sessão e janelas com ícones. O bloco da sessão fica amarelo enquanto o prefixo está ativo. Há ícones próprios para SSH, zoom e última janela visitada.
- **Barra do topo, à direita:** CPU, memória, bateria, data, hora e nome da máquina. CPU fica vermelha a partir de 85%, memória a partir de 90% e bateria até 20% fora da tomada. A telemetria some em terminais com menos de 120 colunas.
- **Barra de cada painel:** número, diretório e programa em execução. É colorida no painel ativo e neutra nos inativos.
- **Linhas:** usam a cor da borda da janela ativa do Hyprland, lida do tema atual do Omarchy. Em degradês, vale a primeira cor.

## Requisitos

- Linux e tmux recente (testado no 3.8)
- Uma [Nerd Font](https://www.nerdfonts.com) no terminal

O Omarchy é opcional: sem ele, as linhas usam o azul do terminal.

## Instalação

### Com TPM

No `~/.config/tmux/tmux.conf`:

```tmux
set -g @plugin 'dctoigo/tmux-omarchy-theme'
```

Recarregue a configuração e use `prefixo` + `I` para instalar.

Se você usa o tmux-continuum, coloque o tema **antes** dele na lista. O continuum acrescenta o salvamento automático ao `status-right`, e o tema apagaria isso se carregasse depois.

### Manual

```bash
git clone https://github.com/dctoigo/tmux-omarchy-theme ~/.config/tmux/plugins/tmux-omarchy-theme
```

No `tmux.conf`, antes da linha do TPM, se houver:

```tmux
run '~/.config/tmux/plugins/tmux-omarchy-theme/omarchy-theme.tmux'
```

### Troca de tema no Omarchy

Para as linhas mudarem de cor junto com o tema, instale o hook a partir da pasta do plugin:

```bash
omarchy hook install theme-set hooks/20-tmux-border
```

### Opcional: janelas com o nome do diretório

```tmux
set -gw automatic-rename on
set -gw automatic-rename-format '#{b:pane_current_path}'
```

### Opcional: diretório repetido no Neovim (LazyVim)

Com o foco na árvore de arquivos (neo-tree), a barra de status do Neovim mostra só o diretório, que a barra do painel já exibe. Para mostrar ali o modo e a branch quando estiver no tmux, crie `~/.config/nvim/lua/plugins/lualine-tmux.lua` e reabra o Neovim:

```lua
-- Inside tmux, the pane bar already shows the working directory. Lualine's
-- neo-tree extension shows only that, so swap it for the mode and git branch.
return {
	"nvim-lualine/lualine.nvim",
	opts = function(_, opts)
		if not vim.env.TMUX then
			return
		end
		opts.extensions = vim.tbl_filter(function(extension)
			return extension ~= "neo-tree"
		end, opts.extensions or {})
		table.insert(opts.extensions, {
			filetypes = { "neo-tree" },
			sections = { lualine_a = { "mode" }, lualine_b = { "branch" } },
		})
	end,
}
```

### Opcional: respiro entre o Neovim e a barra do painel (LazyVim)

O tmux não tem espaçamento interno para painéis, então a barra de status do Neovim encosta na barra do painel. Para deixar uma linha em branco entre elas quando estiver no tmux, crie `~/.config/nvim/lua/plugins/tmux-spacing.lua` e reabra o Neovim:

```lua
-- Inside tmux, keep the command line row free so there is a blank line between
-- lualine and the pane bar. Noice sets cmdheight to 0 when it starts, one
-- scheduled step after VeryLazy, so set it back two steps after.
return {
	"folke/noice.nvim",
	init = function()
		if not vim.env.TMUX then
			return
		end
		vim.api.nvim_create_autocmd("User", {
			pattern = "VeryLazy",
			once = true,
			callback = function()
				vim.schedule(function()
					vim.schedule(function()
						vim.o.cmdheight = 1
					end)
				end)
			end,
		})
	end,
}
```

## Ajustes

Coloque as mudanças no `tmux.conf` depois da linha que carrega o tema.

| Quero | Como |
|---|---|
| Linhas mais finas | `set -g pane-border-lines single` e troque `━` por `─` em `status-format[1]`, no `theme.conf` |
| Sem a linha abaixo da barra | `set -g status on` |
| Sem a barra dos painéis | `set -g pane-border-status off` |
| Outros limites de alerta | edite `scripts/telemetry.sh` |

## Referências

O tema combina ideias de três projetos:

| Projeto | O que inspirou | O que foi usado | Licença |
|---|---|---|---|
| [tokyo-night-tmux](https://github.com/janoamaral/tokyo-night-tmux), de Lógico Software | Barra do topo: bloco da sessão, janelas com ícones, data e hora | Estilo, ícones e trechos adaptados do formato da sessão e das janelas | MIT ([cópia](licenses/tokyo-night-tmux.md)) |
| [catppuccin/tmux](https://github.com/catppuccin/tmux) | Módulos de CPU, memória e energia com ícone colorido | Só a ideia visual; o script foi escrito do zero | MIT |
| [tmux2k](https://github.com/2KAbhishek/tmux2k), de 2KAbhishek | Segmentos encadeados por setas, na barra dos painéis | Só a ideia visual, sem código | GPL-3.0 |

As cores e o hook de troca de tema se apoiam no [Omarchy](https://omarchy.org). Este projeto não tem vínculo com nenhum deles.

Desenvolvido com a ajuda do [Claude Code](https://claude.com/claude-code).

## Licença

[MIT](LICENSE)
